import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:utp_hub/core/services/account_service.dart';
import 'package:utp_hub/core/services/calendar_sync_service.dart';
import 'package:utp_hub/core/utils/task_date_helper.dart';
import 'package:utp_hub/data/datasources/academic_local_data_source.dart';
import 'package:utp_hub/data/datasources/academic_remote_data_source.dart';
import 'package:utp_hub/data/repositories/academic_repository_impl.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';

import 'moodle_remote_datasource_test.dart' show MemoryStore;

const cachedMoodle = AssignmentTask(
  id: 'MOODLE-1',
  title: 'Anterior Moodle',
  course: 'Curso',
  deadline: '',
  remainingTime: '',
  isSubmitted: false,
  platform: 'Moodle',
);
const cachedTeams = AssignmentTask(
  id: 'TEAMS-class-task',
  title: 'Anterior Teams',
  course: 'Curso',
  deadline: '',
  remainingTime: '',
  isSubmitted: false,
  platform: 'Teams',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Empty success clears only Moodle, Teams failure retains its cache and timestamp', () async {
    final local = AcademicLocalDataSourceImpl();
    await local.saveAssignments([cachedMoodle, cachedTeams]);
    final store = MemoryStore();
    store.values['moodle_token'] = 'test-token';
    store.values['teams_session'] = jsonEncode({
      'access_token': 'graph-test',
      'expires_at': '2099-01-01',
    });
    final client = MockClient((request) async {
      if (request.url.host == 'graph.microsoft.com') {
        return http.Response('{}', 403);
      }
      return http.Response(
        jsonEncode(
          request.bodyFields['wsfunction'] == 'core_webservice_get_site_info'
              ? {'userid': 42}
              : [],
        ),
        200,
      );
    });
    final repo = AcademicRepositoryImpl(
      localDataSource: local,
      remoteDataSource: AcademicRemoteDataSourceImpl(
        client: client,
        accounts: AccountService(store: store),
      ),
    );
    final tasks = await repo.syncAssignments();
    expect(tasks.map((t) => t.id), ['TEAMS-class-task']);
    expect(repo.syncErrors.keys, ['Teams']);
    expect(repo.platformLastSync.keys, ['Moodle']);
    final reloaded = AcademicLocalDataSourceImpl();
    await reloaded.loadCachedData();
    expect(reloaded.getAssignments().map((t) => t.id), ['TEAMS-class-task']);
  });

  test('Both platforms failing preserves cache and never reports a new successful time', () async {
    final local = AcademicLocalDataSourceImpl();
    await local.saveAssignments([cachedMoodle, cachedTeams]);
    final repo = AcademicRepositoryImpl(
      localDataSource: local,
      remoteDataSource: AcademicRemoteDataSourceImpl(
        accounts: AccountService(store: MemoryStore()),
      ),
    );
    expect(await repo.syncAssignments(), hasLength(2));
    expect(repo.platformLastSync, isEmpty);
    expect(repo.syncErrors, hasLength(2));
  });

  test(
    'Persisted empty cache stays empty after restart without demo assignments',
    () async {
      final local = AcademicLocalDataSourceImpl();
      await local.saveAssignments([]);
      await local.saveAnnouncements([]);
      final fresh = AcademicLocalDataSourceImpl();
      await fresh.loadCachedData();
      expect(fresh.getAssignments(), isEmpty);
      expect(fresh.getAnnouncements(), isEmpty);
    },
  );

  test(
    'Legacy mixed demo cache is not displayed as authenticated data',
    () async {
      SharedPreferences.setMockInitialValues({
        'utp_cached_assignments_json': ['{"id":"TEAMS-01"}'],
      });
      final local = AcademicLocalDataSourceImpl();
      await local.loadCachedData();
      expect(local.getAssignments(), isEmpty);
    },
  );

  test('Expired tasks do not trigger an upcoming deadline alert', () {
    final task = AssignmentTask(
      id: 'expired',
      title: '',
      course: '',
      deadline: '',
      remainingTime: '',
      isSubmitted: false,
      platform: 'Moodle',
      dueDate: DateTime(2026, 10, 5, 12),
    );
    expect(
      TaskDateHelper.isNearExpiration(task, now: DateTime(2026, 10, 5, 13)),
      false,
    );
    expect(
      TaskDateHelper.remainingLabel(task, now: DateTime(2026, 10, 5, 13)),
      'Vencida',
    );
  });

  test('Two unknown deadlines compare symmetrically', () {
    expect(TaskDateHelper.compareTasks(cachedMoodle, cachedMoodle), 0);
    expect(
      TaskDateHelper.compareTasks(cachedMoodle, cachedTeams),
      -TaskDateHelper.compareTasks(cachedTeams, cachedMoodle),
    );
  });

  test('ISO timestamp preserves its timezone instead of falling back to end of day', () {
    final date = TaskDateHelper.parseDeadline('2026-10-05T15:30:00Z');
    expect(date?.toUtc(), DateTime.utc(2026, 10, 5, 15, 30));
  });

  test('Calendar has actual start/end, distinct days and CRLF', () {
    final content = CalendarSyncService.generateIcsContent(
      now: DateTime.utc(2026, 10, 5),
    );
    final unfolded = content.replaceAll('\r\n ', '');
    expect(unfolded, contains('DTSTART:20261005T225000Z'));
    expect(unfolded, contains('DTEND:20261006T002500Z'));
    expect(unfolded, contains('BYDAY=MO'));
    expect(unfolded, contains('BYDAY=WE'));
    expect(unfolded, contains('COUNT=16'));
    expect(
      content.split('\r\n').every((line) => utf8.encode(line).length <= 75),
      true,
    );
  });

  test('Rejected Moodle credentials preserve the previous session', () async {
    final store = MemoryStore();
    store.values['moodle_token'] = 'old';
    var reset = false;
    final accounts = AccountService(
      store: store,
      client: MockClient(
        (_) async => http.Response('{"errorcode":"invalidtoken"}', 200),
      ),
    );
    await expectLater(
      accounts.connectMoodle(
        'bad',
        beforeSave: () async {
          reset = true;
        },
      ),
      throwsA(isA<ConnectionException>()),
    );
    expect(reset, false);
    expect(store.values['moodle_token'], 'old');
  });
  test(
    'Invalid calendar dates are rejected instead of silently rolling over',
    () {
      expect(TaskDateHelper.parseDeadline('31 Feb 2026 • 23:59'), isNull);
      expect(TaskDateHelper.parseDeadline('2026-15-07 11:59 PM'), isNull);
    },
  );
}
