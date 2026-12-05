import 'package:cash_client_desktop/provisioning/config_verifier.dart';
import 'package:cash_client_desktop/provisioning/provisioning_controller.dart';
import 'package:cash_client_desktop/provisioning/status_check_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import 'config_signer.dart';
import 'fake_company_backend.dart';
import 'fixed_random.dart';
import 'memory_provisioning_store.dart';

void main() {
  const offsetSeconds = 120;
  late ConfigSigner signer;
  late FakeCompanyBackend backend;
  late DateTime now;
  late ProvisioningController provisioning;
  late StatusCheckScheduler scheduler;

  setUp(() async {
    signer = await ConfigSigner.create();
    backend = FakeCompanyBackend();
    now = DateTime.utc(2026, 12, 5, 9);
    final store = MemoryProvisioningStore(
      appId: ConfigSigner.appId,
      config: await signer.sign(),
    );
    provisioning = ProvisioningController(
      api: backend.api(now: () => now),
      store: store,
      verifier: ConfigVerifier(
        publicKey: signer.publicKey,
        keyId: ConfigSigner.keyId,
        allowPlainHttp: false,
      ),
      readDeviceId: () async => ConfigSigner.deviceId,
      now: () => now,
    );
    await provisioning.start();
    await provisioning.statusCheck;
    // No start(): the test drives tick() itself instead of real timers.
    scheduler = StatusCheckScheduler(
      provisioning: provisioning,
      now: () => now,
      random: FixedRandom(offsetSeconds),
    );
  });

  Future<void> tickAt(Duration sinceStart) async {
    now = DateTime.utc(2026, 12, 5, 9).add(sinceStart);
    scheduler.tick();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  test('the next check is 30 minutes plus the offset after the last',
      () {
    expect(
      scheduler.nextDueAt,
      DateTime.utc(2026, 12, 5, 9, 32),
    );
  });

  test('checks when due, not before', () async {
    for (var minute = 1; minute <= 31; minute++) {
      await tickAt(Duration(minutes: minute));
    }
    expect(backend.statusCalls, 1);

    await tickAt(const Duration(minutes: 32));
    expect(backend.statusCalls, 2);
  });

  test('a long gap between ticks means the PC woke up', () async {
    await tickAt(const Duration(minutes: 1));
    await tickAt(const Duration(minutes: 20));

    expect(backend.statusCalls, 2);
  });

  test('the window coming back checks, unless a check just ran', () async {
    scheduler.onForeground();
    await Future<void>.delayed(Duration.zero);
    expect(backend.statusCalls, 1);

    now = now.add(const Duration(minutes: 6));
    scheduler.onForeground();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(backend.statusCalls, 2);
  });
}
