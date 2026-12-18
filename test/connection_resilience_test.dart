import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:utp_hub/core/services/account_service.dart';
import 'package:utp_hub/core/services/resilient_http.dart';
import 'package:utp_hub/data/datasources/academic_remote_data_source.dart';

import 'moodle_remote_datasource_test.dart' show MemoryStore;

MemoryStore connectedStore({bool expired = false}) => MemoryStore()
  ..values['teams_client_id'] = 'client'
  ..values['teams_session'] = jsonEncode({
    'access_token': 'old',
    'refresh_token': 'refresh',
    'expires_at': expired ? '2000-01-01' : '2099-01-01',
  });

void main() {
  test(
    'Temporary responses retry with fresh requests and bounded backoff',
    () async {
      final pauses = <Duration>[];
      var count = 0;
      final requests = ResilientHttp(
        MockClient((request) async {
          count++;
          expect(request.followRedirects, false);
          expect(request.bodyFields['query'], 'read');
          return http.Response('{}', count < 3 ? 503 : 200);
        }),
        delay: (duration) async => pauses.add(duration),
      );
      final response = await requests.post(Uri.https('example.com', '/'), {
        'query': 'read',
      });
      expect(response.statusCode, 200);
      expect(count, 3);
      expect(pauses, [const Duration(seconds: 1), const Duration(seconds: 2)]);
    },
  );

  test(
    'Network failure can recover and never retries beyond three attempts',
    () async {
      var count = 0;
      final requests = ResilientHttp(
        MockClient((_) async {
          count++;
          throw http.ClientException('offline');
        }),
        delay: (_) async {},
      );
      await expectLater(
        requests.post(Uri.https('example.com', '/'), {}),
        throwsA(isA<http.ClientException>()),
      );
      expect(count, 3);
    },
  );

  test(
    'Short Retry-After is respected and long throttling is deferred',
    () async {
      var count = 0;
      final pauses = <Duration>[];
      final requests = ResilientHttp(
        MockClient((_) async {
          count++;
          return http.Response(
            '{}',
            429,
            headers: {'retry-after': count == 1 ? '4' : '120'},
          );
        }),
        delay: (duration) async => pauses.add(duration),
      );
      expect(
        (await requests.post(Uri.https('example.com', '/'), {})).statusCode,
        429,
      );
      expect(count, 2);
      expect(pauses, [const Duration(seconds: 4)]);
    },
  );

  test('HTTP date Retry-After also defers a long throttle', () async {
    var count = 0;
    final requests = ResilientHttp(
      MockClient((_) async {
        count++;
        return http.Response(
          '{}',
          429,
          headers: {'retry-after': 'Thu, 01 Jan 2099 00:00:00 GMT'},
        );
      }),
      delay: (_) async => fail('Must defer this request'),
    );
    await requests.post(Uri.https('example.com', '/'), {});
    expect(count, 1);
  });

  test(
    'Permission and authentication failures are not blindly retried',
    () async {
      for (final code in [400, 401, 403]) {
        var count = 0;
        final requests = ResilientHttp(
          MockClient((_) async {
            count++;
            return http.Response('{}', code);
          }),
          delay: (_) async => fail('Must not retry'),
        );
        expect(
          (await requests.post(Uri.https('example.com', '/'), {})).statusCode,
          code,
        );
        expect(count, 1);
      }
    },
  );

  test('Graph 401 refreshes once and reuses the token for subsequent queries', () async {
    final store = connectedStore();
    var refreshes = 0;
    final accounts = AccountService(
      store: store,
      client: MockClient((_) async {
        refreshes++;
        return http.Response(
          '{"access_token":"new","refresh_token":"rotated","expires_in":3600}',
          200,
        );
      }),
    );
    var rejected = 0;
    final ds = AcademicRemoteDataSourceImpl(
      accounts: accounts,
      client: MockClient((request) async {
        if (request.headers['Authorization'] == 'Bearer old') {
          rejected++;
          return http.Response('{}', 401);
        }
        expect(request.headers['Authorization'], 'Bearer new');
        return http.Response(
          request.url.path == '/v1.0/me' ? '{"id":"student"}' : '{"value":[]}',
          200,
        );
      }),
    );
    expect(await ds.getTeamsAssignments('old'), isEmpty);
    expect(rejected, 1);
    expect(refreshes, 1);
    expect(
      jsonDecode(store.values['teams_session']!)['refresh_token'],
      'rotated',
    );
  });

  test('Repeated Graph 401 terminates after one renewal', () async {
    var refreshes = 0;
    var queries = 0;
    final accounts = AccountService(
      store: connectedStore(),
      client: MockClient((_) async {
        refreshes++;
        return http.Response('{"access_token":"new","expires_in":3600}', 200);
      }),
    );
    final ds = AcademicRemoteDataSourceImpl(
      accounts: accounts,
      client: MockClient((_) async {
        queries++;
        return http.Response('{}', 401);
      }),
    );
    await expectLater(
      ds.getTeamsAssignments('old'),
      throwsA(
        isA<ConnectionException>().having(
          (e) => e.requiresSignIn,
          'requiresSignIn',
          true,
        ),
      ),
    );
    expect(refreshes, 1);
    expect(queries, 2);
  });

  test(
    'Restarted service reads the rotated session without another login',
    () async {
      final store = connectedStore(expired: true);
      await AccountService(
        store: store,
        client: MockClient(
          (_) async =>
              http.Response('{"access_token":"new","expires_in":3600}', 200),
        ),
      ).teamsAccessToken();
      final restarted = AccountService(
        store: store,
        client: MockClient((_) async => throw StateError('No renewal needed')),
      );
      expect(await restarted.teamsAccessToken(), 'new');
      expect(
        jsonDecode(store.values['teams_session']!)['refresh_token'],
        'refresh',
      );
    },
  );

  test(
    'Microsoft invalid_grant preserves the session and requires user login',
    () async {
      final store = connectedStore(expired: true);
      final original = store.values['teams_session'];
      var requests = 0;
      final accounts = AccountService(
        store: store,
        client: MockClient((_) async {
          requests++;
          return http.Response('{"error":"invalid_grant"}', 400);
        }),
      );
      await expectLater(
        accounts.teamsAccessToken(),
        throwsA(
          isA<ConnectionException>().having(
            (e) => e.requiresSignIn,
            'requiresSignIn',
            true,
          ),
        ),
      );
      expect(requests, 1);
      expect(store.values['teams_session'], original);
    },
  );

  test('Disconnect during renewal cannot restore the account', () async {
    final store = connectedStore(expired: true);
    final started = Completer<void>();
    final response = Completer<http.Response>();
    final accounts = AccountService(
      store: store,
      client: MockClient((_) async {
        started.complete();
        return response.future;
      }),
    );
    final pending = accounts.teamsAccessToken();
    final result = expectLater(pending, throwsA(isA<ConnectionException>()));
    await started.future;
    await accounts.disconnect('Teams');
    response.complete(
      http.Response('{"access_token":"new","expires_in":3600}', 200),
    );
    await result;
    expect(store.values['teams_session'], isNull);
  });

  test('Concurrent engines cannot overwrite a newer rotated session', () async {
    final store = connectedStore(expired: true);
    final started = Completer<void>();
    final response = Completer<http.Response>();
    final slow = AccountService(
      store: store,
      client: MockClient((_) async {
        started.complete();
        return response.future;
      }),
    );
    final pending = slow.teamsAccessToken();
    final result = expectLater(pending, throwsA(isA<ConnectionException>()));
    await started.future;
    final fast = AccountService(
      store: store,
      client: MockClient(
        (_) async => http.Response(
          '{"access_token":"latest","refresh_token":"latest-refresh","expires_in":3600}',
          200,
        ),
      ),
    );
    expect(await fast.teamsAccessToken(), 'latest');
    response.complete(
      http.Response('{"access_token":"stale","expires_in":3600}', 200),
    );
    await result;
    expect(await slow.teamsAccessToken(), 'latest');
    expect(
      jsonDecode(store.values['teams_session']!)['refresh_token'],
      'latest-refresh',
    );
  });

  test(
    'Missing accounts and Moodle revoked keys do not schedule network retries',
    () async {
      final store = MemoryStore()..values['moodle_token'] = 'expired';
      final ds = AcademicRemoteDataSourceImpl(
        accounts: AccountService(store: store),
        client: MockClient(
          (_) async => http.Response('{"errorcode":"invalidtoken"}', 200),
        ),
      );
      final result = await ds.syncPlatforms();
      expect(result.errors, hasLength(2));
      expect(result.retryablePlatforms, isEmpty);
      expect(store.values['moodle_token'], 'expired');
    },
  );

  test(
    'A temporary platform failure requests retry even when the other succeeds',
    () async {
      final store = connectedStore()..values['moodle_token'] = 'valid';
      final ds = AcademicRemoteDataSourceImpl(
        accounts: AccountService(store: store),
        client: MockClient((request) async {
          if (request.url.host == 'graph.microsoft.com') {
            return http.Response('{}', 429, headers: {'retry-after': '120'});
          }
          return http.Response(
            request.bodyFields['wsfunction'] == 'core_webservice_get_site_info'
                ? '{"userid":42}'
                : '[]',
            200,
          );
        }),
      );
      final result = await ds.syncPlatforms();
      expect(result.tasks.keys, ['Moodle']);
      expect(result.retryablePlatforms, {'Teams'});
    },
  );
}
