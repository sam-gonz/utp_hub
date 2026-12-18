import 'dart:async';

import 'package:http/http.dart' as http;

/// Bounded retries for read-only queries and token requests. A new request is
/// built each time; redirects never forward credentials to another endpoint.
class ResilientHttp {
  final http.Client client;
  final Future<void> Function(Duration) delay;
  ResilientHttp(this.client, {Future<void> Function(Duration)? delay})
    : delay = delay ?? Future<void>.delayed;

  Future<http.Response> post(Uri uri, Map<String, String> body) =>
      send(() => http.Request('POST', uri)..bodyFields = body);

  Future<http.Response> send(http.Request Function() request) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final response = await (() async {
          final outgoing = request()..followRedirects = false;
          return http.Response.fromStream(await client.send(outgoing));
        })().timeout(const Duration(seconds: 15));
        final retryable =
            response.statusCode == 408 ||
            response.statusCode == 429 ||
            response.statusCode == 500 ||
            response.statusCode == 502 ||
            response.statusCode == 503 ||
            response.statusCode == 504;
        if (!retryable || attempt >= 2) return response;
        final retryAfter = _retryAfter(response.headers['retry-after']);
        // Long throttles are left to the next scheduled synchronization.
        if (retryAfter != null && retryAfter > const Duration(seconds: 10)) {
          return response;
        }
        await delay(retryAfter ?? Duration(seconds: 1 << attempt));
      } on TimeoutException {
        if (attempt >= 2) rethrow;
        await delay(Duration(seconds: 1 << attempt));
      } on http.ClientException {
        if (attempt >= 2) rethrow;
        await delay(Duration(seconds: 1 << attempt));
      }
    }
  }

  static Duration? _retryAfter(String? value) {
    if (value == null) return null;
    final seconds = int.tryParse(value);
    if (seconds != null && seconds >= 0) return Duration(seconds: seconds);
    // Retry-After can also contain an IMF-fixdate, e.g. an HTTP Date header.
    final match = RegExp(
      r'^\w{3}, (\d{2}) (\w{3}) (\d{4}) (\d{2}):(\d{2}):(\d{2}) GMT$',
    ).firstMatch(value);
    if (match == null) return null;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months.indexOf(match[2]!);
    if (month < 0) return null;
    final date = DateTime.utc(
      int.parse(match[3]!),
      month + 1,
      int.parse(match[1]!),
      int.parse(match[4]!),
      int.parse(match[5]!),
      int.parse(match[6]!),
    );
    final duration = date.difference(DateTime.now().toUtc());
    return duration.isNegative ? Duration.zero : duration;
  }
}
