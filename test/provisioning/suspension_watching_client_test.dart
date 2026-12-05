import 'dart:convert';

import 'package:cash_client_desktop/provisioning/suspension_watching_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late int suspendedCalls;

  setUp(() => suspendedCalls = 0);

  http.Client watching(http.Response answer) => SuspensionWatchingClient(
        MockClient((_) async => answer),
        onSuspended: () => suspendedCalls++,
      );

  http.Response forbidden(String? code) => http.Response(
        jsonEncode({
          'status': 403,
          'error': 'Forbidden',
          'message': "This credit union's service is suspended. Contact "
              'Bynex Labs.',
          'path': '/api/staff/v1/me',
          if (code != null) 'code': code,
        }),
        403,
      );

  test('403 SERVICE_SUSPENDED is reported and passed on unchanged', () async {
    final response = await watching(forbidden('SERVICE_SUSPENDED'))
        .get(Uri.parse('https://api.test/api/staff/v1/me'));

    expect(suspendedCalls, 1);
    expect(response.statusCode, 403);
    expect(jsonDecode(response.body)['code'], 'SERVICE_SUSPENDED');
  });

  test('other 403s are not a suspension', () async {
    await watching(forbidden(null)).get(Uri.parse('https://api.test/x'));
    await watching(http.Response('<html>', 403))
        .get(Uri.parse('https://api.test/x'));

    expect(suspendedCalls, 0);
  });

  test('other statuses pass straight through', () async {
    final response = await watching(http.Response('{"ok":true}', 200))
        .get(Uri.parse('https://api.test/x'));

    expect(response.body, '{"ok":true}');
    expect(suspendedCalls, 0);
  });
}
