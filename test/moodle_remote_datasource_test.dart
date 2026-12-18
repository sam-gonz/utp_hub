import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:utp_hub/core/services/account_service.dart';
import 'package:utp_hub/data/datasources/academic_remote_data_source.dart';

class MemoryStore implements CredentialStore {
  final values = <String, String>{};
  @override
  Future<bool> compareAndWrite(
    String key,
    String expected,
    String value,
  ) async {
    if (values[key] != expected) return false;
    values[key] = value;
    return true;
  }

  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

void main() {
  test(
    'Moodle reads authenticated courses, module URL and group submission',
    () async {
      final calls = <String>[];
      final client = MockClient((request) async {
        final p = request.bodyFields;
        expect(p['wstoken'], 'test-token');
        final function = p['wsfunction']!;
        calls.add(function);
        return http.Response(
          jsonEncode(switch (function) {
            'core_webservice_get_site_info' => {'userid': 42},
            'core_enrol_get_users_courses' => [
              {'id': 7, 'fullname': 'Curso real'},
            ],
            'mod_assign_get_assignments' => {
              'courses': [
                {
                  'id': 7,
                  'assignments': [
                    {
                      'id': 99,
                      'cmid': 123,
                      'name': 'Entrega',
                      'duedate': 1791248400,
                    },
                    {'id': 100, 'cmid': 124, 'name': 'Sin fecha', 'duedate': 0},
                  ],
                },
              ],
            },
            'mod_assign_get_submission_status' => {
              'lastattempt': {
                'teamsubmission': {'status': 'submitted'},
              },
            },
            _ => throw StateError(function),
          }),
          200,
        );
      });
      final ds = AcademicRemoteDataSourceImpl(
        client: client,
        accounts: AccountService(store: MemoryStore()),
      );
      final tasks = await ds.getMoodleAssignments('test-token');
      expect(tasks.length, 2);
      expect(tasks.first.id, 'MOODLE-99');
      expect(tasks.first.isSubmitted, true);
      expect(tasks.first.url, endsWith('id=123'));
      expect(tasks.last.dueDate, isNull);
      expect(
        calls.where((f) => f == 'mod_assign_get_submission_status').length,
        2,
      );
    },
  );

  test(
    'Moodle HTTP 200 exception is an error, never an empty success',
    () async {
      final ds = AcademicRemoteDataSourceImpl(
        client: MockClient(
          (_) async => http.Response(
            '{"exception":"invalid_parameter_exception","errorcode":"invalidtoken"}',
            200,
          ),
        ),
      );
      await expectLater(
        ds.getMoodleAssignments('test-token'),
        throwsA(isA<ConnectionException>()),
      );
    },
  );

  test(
    'Teams paginates and uses own returned or reassigned submission',
    () async {
      final client = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer graph-test');
        final path = request.url.path;
        final dynamic data;
        if (path == '/v1.0/me') {
          data = {'id': 'student'};
        } else if (path.endsWith('/classes')) {
          data = {
            'value': [
              {'id': 'class', 'displayName': 'Mi curso'},
            ],
          };
        } else if (path == '/v1.0/education/me/assignments') {
          if (request.url.query.contains('page=2')) {
            data = {
              'value': [
                {'id': 'a2', 'classId': 'class', 'status': 'published'},
              ],
            };
          } else {
            data = {
              'value': [
                {'id': 'a1', 'classId': 'class', 'status': 'published'},
              ],
              '@odata.nextLink': 'https://graph.microsoft.com/v1.0/education/me/assignments?page=2',
            };
          }
        } else if (path.endsWith('/submissions')) {
          data = {
            'value': [
              {
                'recipient': {'userId': 'other'},
                'status': 'submitted',
              },
              {
                'recipient': {'userId': 'student'},
                'status': path.contains('/a1/') ? 'returned' : 'reassigned',
              },
            ],
          };
        } else {
          data = {
            'displayName': 'Tarea',
            'dueDateTime': '2026-10-07T04:59:00Z',
            'webUrl': 'https://teams.microsoft.com/tarea',
          };
        }
        return http.Response(jsonEncode(data), 200);
      });
      final tasks = await AcademicRemoteDataSourceImpl(client: client)
          .getTeamsAssignments('graph-test');
      expect(tasks.length, 2);
      expect(tasks.first.isSubmitted, true);
      expect(tasks.last.isSubmitted, false);
      expect(tasks.first.course, 'Mi curso');
      expect(tasks.first.url, 'https://teams.microsoft.com/tarea');
    },
  );

  test('Graph blocks external pagination before sending the token', () async {
    var externalRequests = 0;
    final client = MockClient((request) async {
      if (request.url.host != 'graph.microsoft.com') externalRequests++;
      if (request.url.path.endsWith('/me')) {
        return http.Response('{"id":"student"}', 200);
      }
      return http.Response(
        '{"value":[],"@odata.nextLink":"https://attacker.invalid/page"}',
        200,
      );
    });
    await expectLater(
      AcademicRemoteDataSourceImpl(client: client)
          .getTeamsAssignments('graph-test'),
      throwsA(isA<ConnectionException>()),
    );
    expect(externalRequests, 0);
  });

  test('No account never fabricates Teams tasks', () async {
    final ds = AcademicRemoteDataSourceImpl(
      accounts: AccountService(store: MemoryStore()),
    );
    final result = await ds.syncPlatforms();
    expect(result.tasks, isEmpty);
    expect(result.errors.keys, containsAll(['Moodle', 'Teams']));
  });

  test('Teams refresh rotates its refresh token in secure storage', () async {
    final store = MemoryStore();
    store.values['teams_client_id'] = 'client';
    store.values['teams_session'] = jsonEncode({
      'access_token': 'old',
      'refresh_token': 'refresh',
      'expires_at': '2000-01-01T00:00:00Z',
    });
    var calls = 0;
    final accounts = AccountService(
      store: store,
      client: MockClient((request) async {
        calls++;
        expect(request.bodyFields['grant_type'], 'refresh_token');
        return http.Response(
          '{"access_token":"new","refresh_token":"rotated","expires_in":3600}',
          200,
        );
      }),
    );
    final results = await Future.wait([
      accounts.teamsAccessToken(),
      accounts.teamsAccessToken(),
    ]);
    expect(results, ['new', 'new']);
    expect(calls, 1);
    expect(
      jsonDecode(store.values['teams_session']!)['refresh_token'],
      'rotated',
    );
  });
  test('Microsoft device login uses the selected tenant and saves only after authorization', () async {
    final store = MemoryStore();
    var polls = 0;
    final accounts = AccountService(
      store: store,
      client: MockClient((request) async {
        expect(
          request.url.path,
          contains('/11111111-1111-1111-1111-111111111111/'),
        );
        expect(request.bodyFields.containsKey('client_secret'), false);
        if (request.url.path.endsWith('/devicecode')) {
          return http.Response(
            '{"device_code":"device","user_code":"CODE","verification_uri":"https://microsoft.com/devicelogin","expires_in":60,"interval":0}',
            200,
          );
        }
        polls++;
        return polls == 1
            ? http.Response('{"error":"authorization_pending"}', 400)
            : http.Response(
                '{"access_token":"authorized","refresh_token":"refresh","expires_in":3600}',
                200,
              );
      }),
    );
    const clientId = '22222222-2222-2222-2222-222222222222';
    final login = await accounts.beginTeamsLogin(
      clientId,
      tenant: '11111111-1111-1111-1111-111111111111',
    );
    expect(store.values['teams_session'], isNull);
    await accounts.completeTeamsLogin(clientId, login);
    expect(polls, 2);
    expect(
      store.values['teams_tenant'],
      '11111111-1111-1111-1111-111111111111',
    );
    expect(await accounts.teamsAccessToken(), 'authorized');
  });

  test('Cancelling Microsoft login never commits a session', () async {
    final store = MemoryStore();
    final accounts = AccountService(store: store);
    final login = DeviceLogin({
      'device_code': 'device',
      'user_code': 'CODE',
      'verification_uri': 'https://microsoft.com/devicelogin',
      'expires_in': 60,
      'interval': 0,
    });
    await expectLater(
      accounts.completeTeamsLogin('client', login, cancelled: () => true),
      throwsA(isA<ConnectionException>()),
    );
    expect(store.values, isEmpty);
  });
}
