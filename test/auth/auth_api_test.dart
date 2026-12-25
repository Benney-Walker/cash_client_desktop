import 'dart:async';
import 'dart:convert';

import 'package:cash_client_desktop/api/api_exception.dart';
import 'package:cash_client_desktop/auth/auth_api.dart';
import 'package:cash_client_desktop/auth/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fakes.dart';

Matcher failsWith(ApiFailure failure) => throwsA(
      isA<ApiException>().having((e) => e.failure, 'failure', failure),
    );

void main() {
  group('AuthApi.login', () {
    test('posts the staff ID and password as JSON to the login endpoint',
        () async {
      final requests = <http.Request>[];
      final api = fakeAuthApi(200, loginBody(), requests: requests);

      await api.login(staffId: 'STF001', password: 'secret pass');

      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.url.toString(), '$testBaseUrl/api/v1/auth/staff/login');
      expect(request.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(request.body), {
        'staffId': 'STF001',
        'password': 'secret pass',
      });
    });

    test('returns the session from a successful response', () async {
      final api = fakeAuthApi(200, loginBody());

      final session = await api.login(staffId: 'STF001', password: 'x');

      expect(session.staffId, 'STF001');
      expect(session.staffName, 'KOFI MENSAH');
      expect(session.roles, ['MANAGER']);
      expect(session.accessToken, 'access-token');
      expect(session.refreshToken, 'refresh-token');
      expect(session.role, StaffRole.manager);
    });

    test('works with a trailing slash or a path prefix on the base URL',
        () async {
      for (final (base, expected) in [
        ('https://api.example.test/',
            'https://api.example.test/api/v1/auth/staff/login'),
        ('https://example.test/bank',
            'https://example.test/bank/api/v1/auth/staff/login'),
      ]) {
        Uri? called;
        final api = AuthApi(
          baseUrl: base,
          client: MockClient((request) async {
            called = request.url;
            return http.Response(loginBody(), 200);
          }),
        );
        await api.login(staffId: 'a', password: 'b');
        expect(called.toString(), expected);
      }
    });

    test("401 means unauthorized (wrong ID or password)", () {
      final api = fakeAuthApi(401, errorBody(401, 'Invalid ID or password'));
      expect(api.login(staffId: 'a', password: 'b'),
          failsWith(ApiFailure.unauthorized));
    });

    test("the backend's code is kept", () async {
      final api = fakeAuthApi(
        409,
        errorBody(409, 'Phone number already exist',
            code: 'STAFF_PHONE_TAKEN'),
      );
      try {
        await api.login(staffId: 'a', password: 'b');
        fail('expected an ApiException');
      } on ApiException catch (e) {
        expect(e.code, 'STAFF_PHONE_TAKEN');
        expect(e.hasCode('STAFF_PHONE_TAKEN'), isTrue);
        expect(e.message, 'Phone number already exist');
      }
    });

    test('400 carries the field messages from the backend', () async {
      final api = fakeAuthApi(
        400,
        validationBody({'staffId': 'Staff Id cannot be null'}),
      );
      try {
        await api.login(staffId: '', password: 'b');
        fail('expected an ApiException');
      } on ApiException catch (e) {
        expect(e.failure, ApiFailure.validation);
        expect(e.message, 'Staff Id cannot be null');
      }
    });

    test('5xx is a server failure', () {
      final api = fakeAuthApi(500, errorBody(500, 'Unexpected error'));
      expect(api.login(staffId: 'a', password: 'b'),
          failsWith(ApiFailure.server));
    });

    test('a 200 without tokens is an unexpected response', () {
      final api = fakeAuthApi(200, jsonEncode({'staffName': 'X', 'roles': []}));
      expect(api.login(staffId: 'a', password: 'b'),
          failsWith(ApiFailure.unexpectedResponse));
    });

    test('a 200 that is not JSON is an unexpected response', () {
      final api = fakeAuthApi(200, '<html>proxy page</html>');
      expect(api.login(staffId: 'a', password: 'b'),
          failsWith(ApiFailure.unexpectedResponse));
    });

    test('a connection error is a network failure', () {
      final api = AuthApi(
        baseUrl: testBaseUrl,
        client: MockClient((_) async => throw http.ClientException('no route')),
      );
      expect(api.login(staffId: 'a', password: 'b'),
          failsWith(ApiFailure.network));
    });

    test('a timeout is a network failure', () {
      final api = AuthApi(
        baseUrl: testBaseUrl,
        timeout: const Duration(milliseconds: 10),
        client: MockClient((_) => Completer<http.Response>().future),
      );
      expect(api.login(staffId: 'a', password: 'b'),
          failsWith(ApiFailure.network));
    });

    test('a missing or invalid base URL is reported, not sent', () {
      for (final base in ['', '   ', 'not a url']) {
        final api = AuthApi(
          baseUrl: base,
          client: MockClient((_) async => fail('should not send')),
        );
        expect(api.login(staffId: 'a', password: 'b'),
            failsWith(ApiFailure.notConfigured));
      }
    });
  });

  group('AuthApi.refresh', () {
    // A token in the backend's shape: three base64url parts.
    const jwt = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJTVEYwMDEifQ.c2lnbmF0dXJl';

    test('reads the new access and refresh tokens (rotation)', () async {
      final requests = <http.Request>[];
      final api = fakeAuthApi(
        200,
        jsonEncode({'authToken': jwt, 'refreshToken': 'next-refresh'}),
        requests: requests,
      );

      final tokens = await api.refresh('refresh-token');

      expect(tokens.accessToken, jwt);
      expect(tokens.refreshToken, 'next-refresh');
      expect(requests.single.url.toString(),
          '$testBaseUrl/api/v1/auth/staff/refresh');
      expect(jsonDecode(requests.single.body),
          {'refreshToken': 'refresh-token'});
    });

    test('still accepts an older backends bare access token', () async {
      final tokens = await fakeAuthApi(200, jwt).refresh('r');

      expect(tokens.accessToken, jwt);
      expect(tokens.refreshToken, isNull);
    });

    test('also accepts the bare token as a quoted JSON string', () async {
      final api = fakeAuthApi(200, jsonEncode(jwt));
      expect((await api.refresh('r')).accessToken, jwt);
    });

    test('ignores surrounding whitespace', () async {
      final api = fakeAuthApi(200, '  $jwt\n');
      expect((await api.refresh('r')).accessToken, jwt);
    });

    test('401 (expired refresh token or inactive staff) is unauthorized', () {
      final api = fakeAuthApi(401, errorBody(401, 'Invalid refresh token'));
      expect(api.refresh('old'),
          failsWith(ApiFailure.unauthorized));
    });

    test('a body that is not a token is an unexpected response', () {
      for (final body in [
        '',
        '<html>proxy page</html>',
        jsonEncode({'authToken': jwt}),
        jsonEncode({'authToken': jwt, 'refreshToken': ''}),
        jsonEncode({'authToken': 'not a jwt', 'refreshToken': 'r'}),
        'not a token',
        jsonEncode(42),
      ]) {
        final api = fakeAuthApi(200, body);
        expect(api.refresh('x'),
            failsWith(ApiFailure.unexpectedResponse),
            reason: body);
      }
    });
  });

  group('AuthApi.logout', () {
    test('posts the refresh token and accepts the 204', () async {
      final requests = <http.Request>[];
      final api = fakeAuthApi(204, '', requests: requests);

      await api.logout('refresh-token');

      expect(requests.single.url.toString(),
          '$testBaseUrl/api/v1/auth/logout');
      expect(jsonDecode(requests.single.body),
          {'refreshToken': 'refresh-token'});
    });

    test('a failure is reported to the caller', () {
      final api = fakeAuthApi(500, errorBody(500, 'Down'));
      expect(api.logout('r'), failsWith(ApiFailure.server));
    });
  });
}
