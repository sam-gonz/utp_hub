import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../../core/services/account_service.dart';
import '../../core/services/resilient_http.dart';
import '../../core/utils/task_date_helper.dart';
import '../../domain/entities/academic_entities.dart';
import '../models/assignment_model.dart';

abstract class AcademicRemoteDataSource {
  Future<List<AssignmentTask>> getAssignments({String? moodleToken});
  Future<List<CampusAnnouncement>> getAnnouncements({String? teamsToken});
  Future<StudentProfile?> getStudentProfile({String? moodleToken});
}

/// Each platform commits independently: a failure never erases the other platform's cache.
class AssignmentSyncResult {
  final Map<String, List<AssignmentTask>> tasks;
  final Map<String, String> errors;
  final Set<String> retryablePlatforms;
  AssignmentSyncResult(this.tasks, this.errors, this.retryablePlatforms);
}

class AcademicRemoteDataSourceImpl implements AcademicRemoteDataSource {
  final http.Client client;
  final AccountService accounts;
  late final ResilientHttp requests = ResilientHttp(client);
  final Map<String, String> _renewedTokens = {};
  static const defaultMoodleBaseUrl = AccountService.moodleBaseUrl;
  static const graphBaseUrl = 'https://graph.microsoft.com/v1.0';
  AcademicRemoteDataSourceImpl({http.Client? client, AccountService? accounts})
    : client = client ?? http.Client(),
      accounts = accounts ?? AccountService.instance;

  Future<AssignmentSyncResult> syncPlatforms({String? moodleToken}) async {
    final tasks = <String, List<AssignmentTask>>{};
    final errors = <String, String>{};
    final retryable = <String>{};
    await Future.wait(
      ['Moodle', 'Teams'].map((platform) async {
        try {
          final token = platform == 'Moodle'
              ? moodleToken ?? await accounts.moodleToken
              : await accounts.teamsAccessToken();
          if (token == null || token.isEmpty) {
            errors[platform] =
                'Conecta tu cuenta de $platform para consultar tus tareas.';
            return;
          }
          tasks[platform] = platform == 'Moodle'
              ? await getMoodleAssignments(token)
              : await getTeamsAssignments(token);
        } catch (e) {
          if ((e is ConnectionException && e.retryable) ||
              e is TimeoutException ||
              e is http.ClientException) {
            retryable.add(platform);
          }
          errors[platform] = e is ConnectionException
              ? e.message
              : 'No se pudo consultar $platform. La cuenta sigue guardada y se reintentará automáticamente.';
        }
      }),
    );
    return AssignmentSyncResult(tasks, errors, retryable);
  }

  @override
  Future<List<AssignmentTask>> getAssignments({String? moodleToken}) async {
    final result = await syncPlatforms(moodleToken: moodleToken);
    if (result.tasks.isEmpty) {
      throw ConnectionException(result.errors.values.join('\n'));
    }
    return result.tasks.values.expand((tasks) => tasks).toList()
      ..sort(TaskDateHelper.compareTasks);
  }

  Future<dynamic> _moodle(
    String token,
    String function, [
    Map<String, String> parameters = const {},
  ]) async {
    final response = await requests.post(
      Uri.parse('$defaultMoodleBaseUrl/webservice/rest/server.php'),
      {
        'wstoken': token,
        'wsfunction': function,
        'moodlewsrestformat': 'json',
        ...parameters,
      },
    );
    if (response.statusCode != 200) {
      throw ConnectionException(
        'Moodle respondió HTTP ${response.statusCode}. Se conserva la última consulta.',
        retryable:
            response.statusCode == 408 ||
            response.statusCode == 429 ||
            response.statusCode >= 500,
      );
    }
    final dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      throw const ConnectionException('Respuesta inválida de Moodle.');
    }
    if (data is Map &&
        (data['exception'] != null || data['errorcode'] != null)) {
      final signIn = {
        'invalidtoken',
        'expiredtoken',
      }.contains(data['errorcode']);
      throw ConnectionException(
        signIn
            ? 'La clave de Moodle expiró o fue revocada. Introduce una clave nueva; la última consulta sigue disponible.'
            : 'Moodle rechazó la consulta (${data['errorcode'] ?? 'servicios web'}). Revisa los permisos del servicio móvil.',
        requiresSignIn: signIn,
      );
    }
    return data;
  }

  Future<List<AssignmentTask>> getMoodleAssignments(String token) async {
    final site = await _moodle(
      token,
      'core_webservice_get_site_info',
    ) as Map<String, dynamic>;
    final userId = site['userid'];
    if (userId == null) {
      throw const ConnectionException(
        'Moodle no devolvió el usuario autenticado.',
      );
    }
    final courses = await _moodle(token, 'core_enrol_get_users_courses', {
      'userid': '$userId',
    }) as List;
    if (courses.isEmpty) return [];
    final parameters = <String, String>{};
    final names = <String, String>{};
    for (var i = 0; i < courses.length; i++) {
      parameters['courseids[$i]'] = '${courses[i]['id']}';
      names['${courses[i]['id']}'] = '${courses[i]['fullname'] ?? ''}';
    }
    final data = await _moodle(
      token,
      'mod_assign_get_assignments',
      parameters,
    ) as Map<String, dynamic>;
    if (data['warnings'] is List && (data['warnings'] as List).isNotEmpty) {
      throw const ConnectionException(
        'Moodle devolvió una consulta incompleta. Se conserva la última consulta.',
      );
    }
    if (data['courses'] is! List) {
      throw const ConnectionException('Moodle no devolvió la lista de tareas.');
    }
    final result = <AssignmentTask>[];
    // Limited batches avoid a long serial request for every submission and excessive concurrency.
    final jobs = <Future<AssignmentTask> Function()>[];
    for (final course in data['courses'] as List) {
      for (final task in (course['assignments'] as List? ?? [])) {
        jobs.add(() async {
          final id = '${task['id']}';
          final status = await _moodle(
            token,
            'mod_assign_get_submission_status',
            {'assignid': id, 'userid': '$userId'},
          ) as Map<String, dynamic>;
          final attempt = status['lastattempt'] as Map<String, dynamic>?;
          final submission = attempt?['submission'] as Map<String, dynamic>?;
          final teamSubmission =
              attempt?['teamsubmission'] as Map<String, dynamic>?;
          final submitted =
              submission?['status'] == 'submitted' ||
              teamSubmission?['status'] == 'submitted';
          final seconds = (task['duedate'] as num?)?.toInt() ?? 0;
          final due = seconds > 0
              ? DateTime.fromMillisecondsSinceEpoch(seconds * 1000)
              : null;
          return AssignmentModel(
            id: 'MOODLE-$id',
            title: '${task['name'] ?? 'Sin título'}',
            course:
                names['${course['id']}'] ?? '${course['fullname'] ?? 'Moodle'}',
            deadline: TaskDateHelper.formatDeadline(due),
            remainingTime: '',
            isSubmitted: submitted,
            platform: 'Moodle',
            dueDate: due,
            url: '$defaultMoodleBaseUrl/mod/assign/view.php?id=${task['cmid']}',
          );
        });
      }
    }
    for (var start = 0; start < jobs.length; start += 4) {
      result.addAll(
        await Future.wait(jobs.skip(start).take(4).map((job) => job())),
      );
    }
    return result;
  }

  Future<Map<String, dynamic>> _graph(String token, String path) async {
    final uri = Uri.parse(
      path.startsWith('https://') ? path : '$graphBaseUrl/$path',
    );
    if (uri.scheme != 'https' ||
        uri.host != 'graph.microsoft.com' ||
        uri.port != 443) {
      throw const ConnectionException(
        'Microsoft devolvió un enlace de paginación inválido.',
      );
    }
    Future<http.Response> query(String accessToken) => requests.send(
      () =>
          http.Request('GET', uri)
            ..headers['Authorization'] = 'Bearer $accessToken',
    );
    final activeToken = _renewedTokens[token] ?? token;
    var response = await query(activeToken);
    if (response.statusCode == 401) {
      final renewed = await accounts.teamsAccessToken(
        rejectedToken: activeToken,
      );
      if (renewed != null && renewed != activeToken) {
        _renewedTokens.clear();
        _renewedTokens[token] = renewed;
        response = await query(renewed);
      }
    }
    if (response.statusCode == 401) {
      throw const ConnectionException(
        'La sesión de Teams expiró. Reconecta tu cuenta.',
        requiresSignIn: true,
      );
    }
    if (response.statusCode == 403) {
      throw const ConnectionException(
        'UTP no autorizó los permisos de lectura de Teams. Solicita consentimiento del administrador.',
      );
    }
    if (response.statusCode == 429) {
      throw const ConnectionException(
        'Microsoft limitó las consultas. Vuelve a intentarlo en unos minutos.',
        retryable: true,
      );
    }
    if (response.statusCode != 200) {
      throw ConnectionException(
        'Teams respondió HTTP ${response.statusCode}. Se conserva la última consulta.',
        retryable: response.statusCode == 408 || response.statusCode >= 500,
      );
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['error'] != null) {
      throw const ConnectionException(
        'Microsoft rechazó la consulta de Teams.',
      );
    }
    return data;
  }

  Future<List<Map<String, dynamic>>> _graphList(
    String token,
    String path,
  ) async {
    final result = <Map<String, dynamic>>[];
    String? next = path;
    final seen = <String>{};
    while (next != null) {
      if (!seen.add(next)) {
        throw const ConnectionException('Paginación repetida en Teams.');
      }
      final data = await _graph(token, next);
      if (data['value'] is! List) {
        throw const ConnectionException('Teams no devolvió una lista válida.');
      }
      result.addAll((data['value'] as List).cast<Map<String, dynamic>>());
      next = data['@odata.nextLink'] as String?;
    }
    return result;
  }

  Future<List<AssignmentTask>> getTeamsAssignments(String token) async {
    final me = await _graph(token, 'me?\$select=id');
    final classes = await _graphList(
      token,
      'education/me/classes?\$select=id,displayName',
    );
    final names = {for (final c in classes) c['id']: c['displayName']};
    final tasks = await _graphList(token, 'education/me/assignments');
    final result = <AssignmentTask>[];
    for (final task in tasks) {
      if (task['status'] == 'draft') continue;
      final classId = Uri.encodeComponent(task['classId'] as String);
      final id = Uri.encodeComponent(task['id'] as String);
      final detail = await _graph(
        token,
        'education/classes/$classId/assignments/$id',
      );
      final submissions = await _graphList(
        token,
        'education/classes/$classId/assignments/$id/submissions',
      );
      final mine = submissions.where(
        (s) => (s['recipient'] as Map?)?['userId'] == me['id'],
      );
      final submitted = mine.any(
        (s) => ['submitted', 'returned'].contains(s['status']),
      );
      final due = DateTime.tryParse(detail['dueDateTime'] as String? ?? '')
          ?.toLocal();
      result.add(
        AssignmentModel(
          id: 'TEAMS-${task['classId']}-${task['id']}',
          title: '${detail['displayName'] ?? 'Sin título'}',
          course: '${names[task['classId']] ?? 'Teams'}',
          deadline: TaskDateHelper.formatDeadline(due),
          remainingTime: '',
          isSubmitted: submitted,
          platform: 'Teams',
          dueDate: due,
          url: detail['webUrl'] as String? ?? 'https://teams.microsoft.com',
        ),
      );
    }
    return result;
  }

  @override
  Future<List<CampusAnnouncement>> getAnnouncements({
    String? teamsToken,
  }) async {
    final token = teamsToken ?? await accounts.teamsAccessToken();
    if (token == null) {
      throw const ConnectionException(
        'Conecta Teams para consultar sus avisos.',
      );
    }
    final teams = await _graphList(
      token,
      'me/joinedTeams?\$select=id,displayName',
    );
    final result = <CampusAnnouncement>[];
    for (final team in teams) {
      final teamId = Uri.encodeComponent(team['id'] as String);
      final channels = await _graphList(
        token,
        'teams/$teamId/channels?\$select=id,displayName',
      );
      for (final channel in channels) {
        final channelId = Uri.encodeComponent(channel['id'] as String);
        final page = await _graph(
          token,
          'teams/$teamId/channels/$channelId/messages?\$top=50',
        );
        final messages = (page['value'] as List).cast<Map<String, dynamic>>();
        for (final message in messages) {
          if (message['deletedDateTime'] != null ||
              message['messageType'] != 'message') {
            continue;
          }
          final content =
              ((message['body'] as Map?)?['content'] as String? ?? '')
                  .replaceAll(RegExp('<[^>]*>'), ' ')
                  .replaceAll('&nbsp;', ' ')
                  .replaceAll('&amp;', '&')
                  .trim();
          if (content.isEmpty) continue;
          result.add(
            AnnouncementModel(
              id: 'TEAMS-$teamId-$channelId-${message['id']}',
              author:
                  '${(message['from'] as Map?)?['user']?['displayName'] ?? 'Teams'}',
              course: '${team['displayName']} • ${channel['displayName']}',
              date: message['createdDateTime'] as String? ?? '',
              snippet: content,
              attachments: ((message['attachments'] as List?) ?? [])
                  .map((a) => '${a['name'] ?? 'Archivo'}')
                  .toList(),
              url: message['webUrl'] as String?,
            ),
          );
        }
      }
    }
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  @override
  Future<StudentProfile?> getStudentProfile({String? moodleToken}) async {
    // Moodle identifies the user but does not expose SIU GPA, credits or enrollment balance.
    return null;
  }
}
