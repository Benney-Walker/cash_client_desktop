import 'dart:convert';
import 'dart:io';

import 'package:cash_client_desktop/provisioning/device_status.dart';
import 'package:cash_client_desktop/provisioning/provisioning_api.dart';
import 'package:cash_client_desktop/provisioning/provisioning_exception.dart';
import 'package:cash_client_desktop/provisioning/provisioning_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const companyUrl = 'https://company.example';
  final now = DateTime.utc(2026, 12, 4, 9);

  http.Response json(int status, Object body) => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
      );

  http.Response error(int status, String? code) => json(status, {
        'timestamp': '2026-12-04T09:14:05.123',
        'status': status,
        'error': 'Error',
        'message': 'English text for logs',
        'path': '/api/v1/provisioning/devices/activate',
        if (code != null) 'code': code,
      });

  ProvisioningApi api(Future<http.Response> Function(http.Request) handler,
          {String baseUrl = companyUrl}) =>
      ProvisioningApi(
        baseUrl: baseUrl,
        client: MockClient(handler),
        now: () => now,
      );

  Matcher fails(ProvisioningFailure failure) => throwsA(
        isA<ProvisioningException>()
            .having((error) => error.failure, 'failure', failure),
      );

  test('register sends the app ID, device ID and platform', () async {
    late http.Request sent;
    final ticket = await api((request) async {
      sent = request;
      return json(200, {'registrationToken': 'token-1', 'expiresInSeconds': 600});
    }).register(appId: 'app-1', deviceId: 'device-1', platform: 'WINDOWS');

    expect(sent.method, 'POST');
    expect(sent.url.toString(),
        '$companyUrl/api/v1/provisioning/devices/register');
    expect(sent.headers['Authorization'], isNull);
    expect(sent.headers['Accept'], 'application/json');
    expect(jsonDecode(sent.body), {
      'appId': 'app-1',
      'deviceId': 'device-1',
      'platform': 'WINDOWS',
    });
    expect(ticket.token, 'token-1');
    expect(ticket.expiresAt, now.add(const Duration(minutes: 10)));
  });

  test('activate sends the token and code and returns the config', () async {
    late http.Request sent;
    final config = await api((request) async {
      sent = request;
      return json(200, {'config': 'a.b.c'});
    }).activate(registrationToken: 'token-1', setupCode: 'K7MQ-3XWP-9HDA');

    expect(sent.url.path, '/api/v1/provisioning/devices/activate');
    expect(jsonDecode(sent.body), {
      'registrationToken': 'token-1',
      'setupCode': 'K7MQ-3XWP-9HDA',
    });
    expect(config, 'a.b.c');
  });

  test('activate errors are read from their code', () async {
    Future<String> activateWith(http.Response response) =>
        api((_) async => response)
            .activate(registrationToken: 't', setupCode: 'c');

    await expectLater(activateWith(error(400, 'INVALID_SETUP_CODE')),
        fails(ProvisioningFailure.invalidSetupCode));
    await expectLater(activateWith(error(401, 'INVALID_TOKEN')),
        fails(ProvisioningFailure.invalidToken));
    await expectLater(activateWith(error(403, 'CREDIT_UNION_INACTIVE')),
        fails(ProvisioningFailure.creditUnionInactive));
    await expectLater(activateWith(error(409, 'DEVICE_ALREADY_TIED')),
        fails(ProvisioningFailure.deviceAlreadyTied));
  });

  test('errors without a code fall back to the status', () async {
    Future<String> activateWith(http.Response response) =>
        api((_) async => response)
            .activate(registrationToken: 't', setupCode: 'c');

    await expectLater(activateWith(error(400, null)),
        fails(ProvisioningFailure.validation));
    await expectLater(activateWith(error(409, null)),
        fails(ProvisioningFailure.conflict));
    await expectLater(activateWith(error(503, null)),
        fails(ProvisioningFailure.server));
    await expectLater(activateWith(http.Response('<html>', 502)),
        fails(ProvisioningFailure.server));
    await expectLater(activateWith(error(404, null)),
        fails(ProvisioningFailure.unexpected));
  });

  test('status reads ACTIVE, RELEASED and an updated config', () async {
    late http.Request sent;
    final active = await api((request) async {
      sent = request;
      return json(200, {'status': 'ACTIVE', 'updatedConfig': null});
    }).status('stored.config.jws');
    expect(jsonDecode(sent.body), {'config': 'stored.config.jws'});
    expect(sent.url.path, '/api/v1/provisioning/devices/status');
    expect(active.status, DeviceStatus.active);
    expect(active.updatedConfig, isNull);

    final updated = await api((_) async =>
            json(200, {'status': 'ACTIVE', 'updatedConfig': 'new.config.jws'}))
        .status('x');
    expect(updated.updatedConfig, 'new.config.jws');

    final released = await api((_) async =>
            json(200, {'status': 'RELEASED', 'updatedConfig': null}))
        .status('x');
    expect(released.status, DeviceStatus.released);

    final suspended = await api((_) async =>
            json(200, {'status': 'SUSPENDED', 'updatedConfig': null}))
        .status('x');
    expect(suspended.status, DeviceStatus.suspended);

    await expectLater(
      api((_) async => error(401, 'INVALID_CONFIG')).status('x'),
      fails(ProvisioningFailure.invalidConfig),
    );
  });

  test('a lost connection is a network failure', () async {
    await expectLater(
      api((_) async => throw const SocketException('offline')).status('x'),
      fails(ProvisioningFailure.network),
    );
    await expectLater(
      api((_) async => throw http.ClientException('reset')).status('x'),
      fails(ProvisioningFailure.network),
    );
  });

  test('a build without the company address sends nothing', () async {
    var called = false;
    await expectLater(
      api((_) async {
        called = true;
        return json(200, {});
      }, baseUrl: '')
          .register(appId: 'a', deviceId: 'd', platform: 'WINDOWS'),
      fails(ProvisioningFailure.notConfigured),
    );
    expect(called, isFalse);
  });

  test('a 200 without the expected fields is unexpected', () async {
    await expectLater(
      api((_) async => json(200, {'config': ''}))
          .activate(registrationToken: 't', setupCode: 'c'),
      fails(ProvisioningFailure.unexpected),
    );
    await expectLater(
      api((_) async => json(200, {'status': 'MAYBE'})).status('x'),
      fails(ProvisioningFailure.unexpected),
    );
  });
}
