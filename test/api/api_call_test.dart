import 'package:cash_client_desktop/api/api_call.dart';
import 'package:cash_client_desktop/api/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  const timeout = Duration(seconds: 1);

  Future<http.Response> answer(int status) async => http.Response('{}', status);

  group('isSuccessStatus', () {
    test('is true for every 2xx', () {
      expect([200, 201, 204, 299].every(isSuccessStatus), isTrue);
    });

    test('is false outside 2xx', () {
      expect([199, 300, 304, 400, 404, 500].any(isSuccessStatus), isFalse);
    });
  });

  group('sendChecked', () {
    test('a create (201), a resend (200) and an empty answer (204) succeed',
        () async {
      for (final status in [201, 200, 204]) {
        final response = await sendChecked(() => answer(status), timeout: timeout);
        expect(response.statusCode, status);
      }
    });

    test('anything outside 2xx becomes an ApiException', () async {
      await expectLater(
        sendChecked(() => answer(409), timeout: timeout),
        throwsA(isA<ApiException>()
            .having((e) => e.failure, 'failure', ApiFailure.conflict)),
      );
      await expectLater(
        sendChecked(() => answer(302), timeout: timeout),
        throwsA(isA<ApiException>()
            .having((e) => e.failure, 'failure', ApiFailure.unexpectedResponse)),
      );
    });

    test('a dropped connection is a network failure', () async {
      await expectLater(
        sendChecked(
          () async => throw http.ClientException('connection dropped'),
          timeout: timeout,
        ),
        throwsA(isA<ApiException>()
            .having((e) => e.failure, 'failure', ApiFailure.network)),
      );
    });
  });
}
