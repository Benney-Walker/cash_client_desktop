import 'dart:convert';

import 'package:cash_client_desktop/provisioning/provisioning_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The company backend's provisioning endpoints, scripted per test.
class FakeCompanyBackend {
  static const String baseUrl = 'https://company.example';

  /// Answers to activate, used in order; the last one repeats.
  List<http.Response> activateAnswers = [];

  /// The answer to the status check, or null to fail the connection.
  http.Response? statusAnswer = ok({'status': 'ACTIVE', 'updatedConfig': null});

  int registerCalls = 0;
  int activateCalls = 0;
  int statusCalls = 0;
  final List<Map<String, dynamic>> activateBodies = [];
  final List<Map<String, dynamic>> registerBodies = [];

  static http.Response ok(Object body) => http.Response(
        jsonEncode(body),
        200,
        headers: {'content-type': 'application/json'},
      );

  static http.Response error(int status, String? code) => http.Response(
        jsonEncode({
          'status': status,
          'message': 'English text',
          'code': ?code,
        }),
        status,
        headers: {'content-type': 'application/json'},
      );

  ProvisioningApi api({DateTime Function()? now}) => ProvisioningApi(
        baseUrl: baseUrl,
        client: MockClient(_handle),
        now: now,
      );

  Future<http.Response> _handle(http.Request request) async {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    switch (request.url.path) {
      case ProvisioningApi.registerPath:
        registerCalls++;
        registerBodies.add(body);
        // As the company backend answers: the token only, valid 10 minutes.
        return ok({'registrationToken': 'token-$registerCalls'});
      case ProvisioningApi.activatePath:
        activateCalls++;
        activateBodies.add(body);
        final index = activateCalls - 1;
        return activateAnswers[index < activateAnswers.length
            ? index
            : activateAnswers.length - 1];
      case ProvisioningApi.statusPath:
        statusCalls++;
        final answer = statusAnswer;
        if (answer == null) {
          throw http.ClientException('offline');
        }
        return answer;
    }
    return error(404, null);
  }
}
