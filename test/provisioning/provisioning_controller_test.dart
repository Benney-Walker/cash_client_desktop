import 'package:cash_client_desktop/provisioning/config_verifier.dart';
import 'package:cash_client_desktop/provisioning/credit_union_config.dart';
import 'package:cash_client_desktop/provisioning/provisioning_controller.dart';
import 'package:cash_client_desktop/provisioning/provisioning_exception.dart';
import 'package:cash_client_desktop/provisioning/provisioning_failure.dart';
import 'package:cash_client_desktop/provisioning/provisioning_phase.dart';
import 'package:cash_client_desktop/provisioning/status_check_outcome.dart';
import 'package:cash_client_desktop/provisioning/status_check_trigger.dart';
import 'package:flutter_test/flutter_test.dart';

import 'config_signer.dart';
import 'fake_company_backend.dart';
import 'memory_provisioning_store.dart';

void main() {
  late ConfigSigner signer;
  late FakeCompanyBackend backend;
  late MemoryProvisioningStore store;

  setUp(() async {
    signer = await ConfigSigner.create();
    backend = FakeCompanyBackend();
    store = MemoryProvisioningStore();
  });

  ProvisioningController controller({
    bool withVerifier = true,
    Future<String> Function()? readDeviceId,
    CreditUnionConfig? developerConfig,
    DateTime Function()? now,
  }) =>
      ProvisioningController(
        api: backend.api(now: now),
        store: store,
        verifier: withVerifier
            ? ConfigVerifier(
                publicKey: signer.publicKey,
                keyId: ConfigSigner.keyId,
                allowPlainHttp: false,
              )
            : null,
        readDeviceId: readDeviceId ?? () async => ConfigSigner.deviceId,
        readDeviceName: () => 'FRONT-DESK-PC (Windows)',
        developerConfig: developerConfig,
        now: now,
      );

  Matcher fails(ProvisioningFailure failure) => throwsA(
        isA<ProvisioningException>()
            .having((error) => error.failure, 'failure', failure),
      );

  group('first launch', () {
    test('makes and keeps an app ID, then asks for setup', () async {
      final provisioning = controller();

      await provisioning.start();

      expect(provisioning.phase, ProvisioningPhase.needsSetup);
      expect(store.appId, matches(RegExp(r'^[0-9a-f-]{36}$')));
      final first = store.appId;
      await controller().start();
      expect(store.appId, first);
      expect(backend.statusCalls, 0);
    });

    test('a build without the public key cannot set up', () async {
      final provisioning = controller(withVerifier: false);

      await provisioning.start();

      expect(provisioning.phase, ProvisioningPhase.failed);
      expect(provisioning.startFailure, ProvisioningFailure.notConfigured);
    });

    test("a computer whose ID can't be read cannot set up", () async {
      final provisioning = controller(
        readDeviceId: () async => throw const ProvisioningException(
          ProvisioningFailure.deviceUnavailable,
        ),
      );

      await provisioning.start();

      expect(provisioning.phase, ProvisioningPhase.failed);
      expect(provisioning.startFailure, ProvisioningFailure.deviceUnavailable);
    });

    test('an app ID that cannot be saved stops setup', () async {
      store.failWrites = true;
      final provisioning = controller();

      await provisioning.start();

      expect(provisioning.phase, ProvisioningPhase.failed);
      expect(provisioning.startFailure, ProvisioningFailure.deviceUnavailable);
    });

    test('a developer build skips setup and the company backend', () async {
      final provisioning = controller(
        developerConfig: const CreditUnionConfig.developer(
          creditUnionName: 'Local',
          backendBaseUrl: 'http://localhost:8080',
        ),
      );

      await provisioning.start();

      expect(provisioning.phase, ProvisioningPhase.ready);
      expect(provisioning.config!.backendBaseUrl, 'http://localhost:8080');
      expect(store.appId, isNull);
      expect(backend.registerCalls + backend.statusCalls, 0);
    });
  });

  group('setup code', () {
    test('registers, activates, stores the config and waits for Continue',
        () async {
      store.appId = ConfigSigner.appId;
      final signed = await signer.sign();
      backend.activateAnswers = [FakeCompanyBackend.ok({'config': signed})];
      final provisioning = controller();
      await provisioning.start();

      final config = await provisioning.activate('K7MQ-3XWP-9HDA');

      expect(backend.registerBodies.single, {
        'appId': ConfigSigner.appId,
        'deviceId': ConfigSigner.deviceId,
        'deviceName': 'FRONT-DESK-PC (Windows)',
        'platform': 'WINDOWS',
      });
      expect(backend.activateBodies.single, {
        'registrationToken': 'token-1',
        'setupCode': 'K7MQ-3XWP-9HDA',
      });
      expect(config.creditUnionName, 'Tarkwa Credit Union');
      expect(store.config, signed);
      expect(provisioning.phase, ProvisioningPhase.needsSetup);

      provisioning.finishSetup(config);

      expect(provisioning.phase, ProvisioningPhase.ready);
      expect(provisioning.config, config);
    });

    test('a wrong code keeps the token for the next try', () async {
      store.appId = ConfigSigner.appId;
      backend.activateAnswers = [
        FakeCompanyBackend.error(400, 'INVALID_SETUP_CODE'),
        FakeCompanyBackend.ok({'config': await signer.sign()}),
      ];
      final provisioning = controller();
      await provisioning.start();

      await expectLater(provisioning.activate('AAAA-BBBB-CCCC'),
          fails(ProvisioningFailure.invalidSetupCode));
      await provisioning.activate('K7MQ-3XWP-9HDA');

      expect(backend.registerCalls, 1);
      expect(store.config, isNotNull);
    });

    test('an expired token is replaced and the code sent once more',
        () async {
      store.appId = ConfigSigner.appId;
      backend.activateAnswers = [
        FakeCompanyBackend.error(401, 'INVALID_TOKEN'),
        FakeCompanyBackend.ok({'config': await signer.sign()}),
      ];
      final provisioning = controller();
      await provisioning.start();

      await provisioning.activate('K7MQ-3XWP-9HDA');

      expect(backend.registerCalls, 2);
      expect(backend.activateBodies.last['registrationToken'], 'token-2');
    });

    test('a token about to run out is renewed before sending', () async {
      store.appId = ConfigSigner.appId;
      var now = DateTime.utc(2026, 12, 4, 9);
      backend.activateAnswers = [
        FakeCompanyBackend.error(400, 'INVALID_SETUP_CODE'),
      ];
      final provisioning = controller(now: () => now);
      await provisioning.start();
      await expectLater(provisioning.activate('AAAA-BBBB-CCCC'),
          fails(ProvisioningFailure.invalidSetupCode));

      now = now.add(const Duration(minutes: 9, seconds: 45));
      await expectLater(provisioning.activate('AAAA-BBBB-CCCC'),
          fails(ProvisioningFailure.invalidSetupCode));

      expect(backend.registerCalls, 2);
    });

    test('a plain 409 is retried once', () async {
      store.appId = ConfigSigner.appId;
      backend.activateAnswers = [
        FakeCompanyBackend.error(409, null),
        FakeCompanyBackend.ok({'config': await signer.sign()}),
      ];
      final provisioning = controller();
      await provisioning.start();

      await provisioning.activate('K7MQ-3XWP-9HDA');

      expect(backend.activateCalls, 2);
    });

    test('a 409 twice in a row means another credit union\'s computer',
        () async {
      store.appId = ConfigSigner.appId;
      // Today the company backend's code is only the status name.
      backend.activateAnswers = [FakeCompanyBackend.error(409, 'CONFLICT')];
      final provisioning = controller();
      await provisioning.start();

      await expectLater(provisioning.activate('K7MQ-3XWP-9HDA'),
          fails(ProvisioningFailure.deviceAlreadyTied));
      expect(backend.activateCalls, 2);
      expect(store.config, isNull);
    });

    test('another credit union\'s computer is refused', () async {
      store.appId = ConfigSigner.appId;
      backend.activateAnswers = [
        FakeCompanyBackend.error(409, 'DEVICE_ALREADY_TIED'),
      ];
      final provisioning = controller();
      await provisioning.start();

      await expectLater(provisioning.activate('K7MQ-3XWP-9HDA'),
          fails(ProvisioningFailure.deviceAlreadyTied));
      expect(backend.activateCalls, 1);
      expect(store.config, isNull);
    });

    test('a config that fails verification is never stored', () async {
      store.appId = ConfigSigner.appId;
      final stranger = await ConfigSigner.create();
      backend.activateAnswers = [
        FakeCompanyBackend.ok({'config': await stranger.sign()}),
      ];
      final provisioning = controller();
      await provisioning.start();

      await expectLater(provisioning.activate('K7MQ-3XWP-9HDA'),
          fails(ProvisioningFailure.invalidConfig));
      expect(store.config, isNull);
    });
  });

  group('at every start', () {
    Future<ProvisioningController> startWithStoredConfig() async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign();
      final provisioning = controller();
      await provisioning.start();
      return provisioning;
    }

    test('a valid stored config opens the credit union at once', () async {
      final provisioning = await startWithStoredConfig();

      expect(provisioning.phase, ProvisioningPhase.ready);
      expect(provisioning.config!.creditUnionName, 'Tarkwa Credit Union');
      await provisioning.statusCheck;
      expect(backend.statusCalls, 1);
      expect(provisioning.phase, ProvisioningPhase.ready);
    });

    test('a changed stored config is deleted and setup shown', () async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign(overrides: {'appId': 'another-install'});
      final provisioning = controller();

      await provisioning.start();

      expect(provisioning.phase, ProvisioningPhase.needsSetup);
      expect(store.config, isNull);
      expect(backend.statusCalls, 0);
    });

    test('a released computer goes back to setup and keeps its app ID',
        () async {
      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'RELEASED', 'updatedConfig': null});
      final provisioning = await startWithStoredConfig();

      await provisioning.statusCheck;

      expect(provisioning.phase, ProvisioningPhase.needsSetup);
      expect(provisioning.config, isNull);
      expect(provisioning.setupNotice, ProvisioningController.releasedNotice);
      expect(store.config, isNull);
      expect(store.appId, ConfigSigner.appId);
    });

    test('a config the backend refuses goes back to setup', () async {
      backend.statusAnswer = FakeCompanyBackend.error(401, 'INVALID_CONFIG');
      final provisioning = await startWithStoredConfig();

      await provisioning.statusCheck;

      expect(provisioning.phase, ProvisioningPhase.needsSetup);
      expect(
        provisioning.setupNotice,
        ProvisioningController.invalidConfigNotice,
      );
    });

    test('no connection keeps the stored config working', () async {
      backend.statusAnswer = null;
      final provisioning = await startWithStoredConfig();

      await provisioning.statusCheck;

      expect(provisioning.phase, ProvisioningPhase.ready);
      expect(store.config, isNotNull);
    });

    test('a server error keeps the stored config working', () async {
      backend.statusAnswer = FakeCompanyBackend.error(500, null);
      final provisioning = await startWithStoredConfig();

      await provisioning.statusCheck;

      expect(provisioning.phase, ProvisioningPhase.ready);
    });

    test('a valid updated config replaces the stored one', () async {
      final updated = await signer.sign(overrides: {
        'creditUnionName': 'Tarkwa Co-operative Credit Union',
        'backendBaseUrl': 'https://new.tarkwacu.com',
      });
      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'ACTIVE', 'updatedConfig': updated});
      final provisioning = await startWithStoredConfig();

      await provisioning.statusCheck;

      expect(provisioning.config!.backendBaseUrl, 'https://new.tarkwacu.com');
      expect(provisioning.config!.creditUnionName,
          'Tarkwa Co-operative Credit Union');
      expect(store.config, updated);
    });

    test('an updated config that fails verification is ignored', () async {
      final stranger = await ConfigSigner.create();
      backend.statusAnswer = FakeCompanyBackend.ok({
        'status': 'ACTIVE',
        'updatedConfig': await stranger.sign(
          overrides: {'backendBaseUrl': 'https://fake.example'},
        ),
      });
      final provisioning = await startWithStoredConfig();
      final original = store.config;

      await provisioning.statusCheck;

      expect(provisioning.config!.backendBaseUrl, 'https://api.tarkwacu.com');
      expect(store.config, original);
    });
  });

  group('suspension (Part 3.4 and 3.7)', () {
    Future<ProvisioningController> startReady({
      DateTime Function()? now,
    }) async {
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign();
      final provisioning = controller(now: now);
      await provisioning.start();
      await provisioning.statusCheck;
      return provisioning;
    }

    test('SUSPENDED keeps the config and app ID', () async {
      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'SUSPENDED', 'updatedConfig': null});
      final provisioning = await startReady();

      expect(provisioning.phase, ProvisioningPhase.suspended);
      expect(provisioning.config, isNotNull);
      expect(store.config, isNotNull);
      expect(store.appId, ConfigSigner.appId);
      expect(provisioning.setupNotice, isNull);
    });

    test('ACTIVE again returns to sign-in', () async {
      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'SUSPENDED', 'updatedConfig': null});
      final provisioning = await startReady();

      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'ACTIVE', 'updatedConfig': null});
      final outcome = await provisioning.retryAfterSuspension();

      expect(outcome, StatusCheckOutcome.active);
      expect(provisioning.phase, ProvisioningPhase.ready);
    });

    test('still suspended, or no connection, stays suspended', () async {
      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'SUSPENDED', 'updatedConfig': null});
      final provisioning = await startReady();

      expect(await provisioning.retryAfterSuspension(),
          StatusCheckOutcome.suspended);
      backend.statusAnswer = null;
      expect(await provisioning.retryAfterSuspension(),
          StatusCheckOutcome.unreachable);
      expect(provisioning.phase, ProvisioningPhase.suspended);
    });

    test('a release while suspended goes back to setup', () async {
      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'SUSPENDED', 'updatedConfig': null});
      final provisioning = await startReady();

      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'RELEASED', 'updatedConfig': null});
      final outcome = await provisioning.retryAfterSuspension();

      expect(outcome, StatusCheckOutcome.backToSetup);
      expect(provisioning.phase, ProvisioningPhase.needsSetup);
      expect(store.config, isNull);
    });

    test('SERVICE_SUSPENDED from the credit union suspends a ready computer',
        () async {
      final provisioning = await startReady();

      provisioning.markSuspended();

      expect(provisioning.phase, ProvisioningPhase.suspended);
      expect(store.config, isNotNull);
    });

    test('SERVICE_SUSPENDED is ignored during setup', () async {
      final provisioning = controller();
      await provisioning.start();

      provisioning.markSuspended();

      expect(provisioning.phase, ProvisioningPhase.needsSetup);
    });

    test('a developer build goes back to sign-in on Try again', () async {
      final provisioning = controller(
        developerConfig: const CreditUnionConfig.developer(
          creditUnionName: 'Local',
          backendBaseUrl: 'http://localhost:8080',
        ),
      );
      await provisioning.start();
      provisioning.markSuspended();

      expect(await provisioning.retryAfterSuspension(),
          StatusCheckOutcome.active);
      expect(provisioning.phase, ProvisioningPhase.ready);
      expect(backend.statusCalls, 0);
    });
  });

  group('when checks run (Part 3.6)', () {
    late DateTime now;

    Future<ProvisioningController> startReady() async {
      now = DateTime.utc(2026, 12, 5, 9);
      store
        ..appId = ConfigSigner.appId
        ..config = await signer.sign();
      final provisioning = controller(now: () => now);
      await provisioning.start();
      await provisioning.statusCheck;
      return provisioning;
    }

    test('a foreground check within five minutes is skipped', () async {
      final provisioning = await startReady();

      now = now.add(const Duration(minutes: 4));
      expect(await provisioning.checkStatus(StatusCheckTrigger.foreground),
          StatusCheckOutcome.skipped);
      now = now.add(const Duration(minutes: 2));
      expect(await provisioning.checkStatus(StatusCheckTrigger.foreground),
          StatusCheckOutcome.active);

      expect(backend.statusCalls, 2);
    });

    test('periodic and Try again checks are never skipped', () async {
      final provisioning = await startReady();

      await provisioning.checkStatus(StatusCheckTrigger.periodic);
      await provisioning.checkStatus(StatusCheckTrigger.retry);

      expect(backend.statusCalls, 3);
    });

    test('a failed check does not count as reaching the server', () async {
      backend.statusAnswer = null;
      final provisioning = await startReady();

      now = now.add(const Duration(minutes: 1));
      backend.statusAnswer =
          FakeCompanyBackend.ok({'status': 'ACTIVE', 'updatedConfig': null});
      expect(await provisioning.checkStatus(StatusCheckTrigger.foreground),
          StatusCheckOutcome.active);
    });

    test('one check at a time', () async {
      final provisioning = await startReady();

      final first = provisioning.checkStatus(StatusCheckTrigger.periodic);
      final second = provisioning.checkStatus(StatusCheckTrigger.retry);
      await Future.wait([first, second]);

      expect(identical(first, second), isTrue);
      expect(backend.statusCalls, 2);
    });

    test('records when the last check finished', () async {
      final provisioning = await startReady();

      expect(provisioning.lastCheckedAt, now);
    });

    test('nothing is checked without a config', () async {
      final provisioning = controller();
      await provisioning.start();

      expect(await provisioning.checkStatus(StatusCheckTrigger.periodic),
          StatusCheckOutcome.skipped);
      expect(backend.statusCalls, 0);
    });
  });
}
