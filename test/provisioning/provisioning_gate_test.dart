import 'package:cash_client_desktop/app/app_services.dart';
import 'package:cash_client_desktop/auth/inactivity_lock.dart';
import 'package:cash_client_desktop/auth/session_manager.dart';
import 'package:cash_client_desktop/provisioning/config_verifier.dart';
import 'package:cash_client_desktop/provisioning/provisioning_controller.dart';
import 'package:cash_client_desktop/provisioning/provisioning_gate.dart';
import 'package:cash_client_desktop/provisioning/suspended_screen_state.dart';
import 'package:cash_client_desktop/settings/theme_controller.dart';
import 'package:cash_client_desktop/shell/sidebar_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import 'config_signer.dart';
import 'fake_company_backend.dart';
import 'memory_provisioning_store.dart';

void main() {
  late ConfigSigner signer;
  late FakeCompanyBackend backend;
  late MemoryProvisioningStore store;
  late List<String> connectedTo;
  late VoidCallback reportSuspended;

  setUp(() async {
    signer = await ConfigSigner.create();
    backend = FakeCompanyBackend();
    store = MemoryProvisioningStore(appId: ConfigSigner.appId);
    connectedTo = [];
  });

  Future<ProvisioningController> pumpGate(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final provisioning = ProvisioningController(
      api: backend.api(),
      store: store,
      verifier: ConfigVerifier(
        publicKey: signer.publicKey,
        keyId: ConfigSigner.keyId,
        allowPlainHttp: false,
      ),
      readDeviceId: () async => ConfigSigner.deviceId,
    );
    await tester.runAsync(provisioning.start);
    final theme = ThemeController(MemoryThemeModeStore());
    await theme.load();
    final sidebar = SidebarController(MemorySidebarStateStore());
    await sidebar.load();

    await tester.pumpWidget(ProvisioningGate(
      provisioning: provisioning,
      theme: theme,
      sidebar: sidebar,
      appInfo: testAppInfo,
      connect: (url, onServiceSuspended) {
        connectedTo.add(url);
        reportSuspended = onServiceSuspended;
        return AppServices(
          sessions: SessionManager(api: fakeAuthApi(200, loginBody())),
          apis: fakeApis(),
          lock: InactivityLock(),
        );
      },
    ));
    await tester.pumpAndSettle();
    return provisioning;
  }

  Future<void> settleAsync(WidgetTester tester) async {
    for (var round = 0; round < 5; round++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  final codeField = find.byKey(const Key('setup.code'));
  final submit = find.byKey(const Key('setup.submit'));

  testWidgets('a new computer shows setup, then the credit union sign-in',
      (tester) async {
    backend.activateAnswers = [
      FakeCompanyBackend.ok({'config': await signer.sign()}),
    ];
    await pumpGate(tester);

    expect(find.byKey(const Key('setup.screen')), findsOneWidget);
    expect(find.text('Set up this computer'), findsOneWidget);
    expect(find.text('Enter your setup code'), findsOneWidget);
    expect(connectedTo, isEmpty);

    await tester.enterText(codeField, 'k7mq3xwp9hda');
    await tester.pump();
    expect(
      tester.widget<TextField>(codeField).controller!.text,
      'K7MQ-3XWP-9HDA',
    );
    await tester.tap(submit);
    await settleAsync(tester);

    expect(find.byKey(const Key('setup.done')), findsOneWidget);
    expect(find.text('Tarkwa Credit Union'), findsOneWidget);
    expect(backend.activateBodies.single['setupCode'], 'K7MQ-3XWP-9HDA');

    await tester.tap(find.byKey(const Key('setup.continue')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('login.title')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('panel.subtitle'))).data,
      'Tarkwa Credit Union',
    );
    expect(connectedTo, ['https://api.tarkwacu.com']);
  });

  testWidgets('a short code is caught before anything is sent',
      (tester) async {
    await pumpGate(tester);

    await tester.enterText(codeField, 'K7MQ-3X');
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Enter the 12-character setup code.'), findsOneWidget);
    expect(backend.registerCalls, 0);
  });

  testWidgets('a wrong code says so and lets staff try again',
      (tester) async {
    backend.activateAnswers = [
      FakeCompanyBackend.error(400, 'INVALID_SETUP_CODE'),
    ];
    await pumpGate(tester);

    await tester.enterText(codeField, 'AAAABBBBCCCC');
    await tester.tap(submit);
    await settleAsync(tester);

    expect(find.byKey(const Key('setup.error')), findsOneWidget);
    expect(
      find.text("That setup code isn't valid. Check it with your credit "
          'union.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('setup.done')), findsNothing);
    expect(tester.widget<TextField>(codeField).enabled, isTrue);
  });

  testWidgets('a computer already set up opens its sign-in directly',
      (tester) async {
    store.config = await signer.sign();

    await pumpGate(tester);

    expect(find.byKey(const Key('setup.screen')), findsNothing);
    expect(find.byKey(const Key('login.title')), findsOneWidget);
    expect(connectedTo, ['https://api.tarkwacu.com']);
  });

  testWidgets('a release found at start goes back to setup with a notice',
      (tester) async {
    store.config = await signer.sign();
    backend.statusAnswer =
        FakeCompanyBackend.ok({'status': 'RELEASED', 'updatedConfig': null});

    final provisioning = await pumpGate(tester);
    await tester.runAsync(() async => provisioning.statusCheck);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('setup.screen')), findsOneWidget);
    expect(find.byKey(const Key('setup.notice')), findsOneWidget);
    expect(find.text(ProvisioningController.releasedNotice), findsOneWidget);
  });

  testWidgets('a suspension found at start shows the suspended screen',
      (tester) async {
    store.config = await signer.sign();
    backend.statusAnswer =
        FakeCompanyBackend.ok({'status': 'SUSPENDED', 'updatedConfig': null});

    final provisioning = await pumpGate(tester);
    await tester.runAsync(() async => provisioning.statusCheck);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('suspended.screen')), findsOneWidget);
    expect(find.text('Access suspended'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('panel.subtitle'))).data,
      'Tarkwa Credit Union',
    );
    expect(store.config, isNotNull);
    expect(find.byKey(const Key('setup.screen')), findsNothing);
  });

  testWidgets('Try again returns to sign-in once the credit union is active',
      (tester) async {
    store.config = await signer.sign();
    backend.statusAnswer =
        FakeCompanyBackend.ok({'status': 'SUSPENDED', 'updatedConfig': null});
    final provisioning = await pumpGate(tester);
    await tester.runAsync(() async => provisioning.statusCheck);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('suspended.tryAgain')));
    await settleAsync(tester);
    expect(
      find.text(SuspendedScreenState.stillSuspendedNotice),
      findsOneWidget,
    );

    backend.statusAnswer =
        FakeCompanyBackend.ok({'status': 'ACTIVE', 'updatedConfig': null});
    await tester.tap(find.byKey(const Key('suspended.tryAgain')));
    await settleAsync(tester);

    expect(find.byKey(const Key('suspended.screen')), findsNothing);
    expect(find.byKey(const Key('login.title')), findsOneWidget);
    expect(connectedTo, hasLength(2));
  });

  testWidgets('Try again without a connection says so and stays',
      (tester) async {
    store.config = await signer.sign();
    backend.statusAnswer =
        FakeCompanyBackend.ok({'status': 'SUSPENDED', 'updatedConfig': null});
    final provisioning = await pumpGate(tester);
    await tester.runAsync(() async => provisioning.statusCheck);
    await tester.pumpAndSettle();

    backend.statusAnswer = null;
    await tester.tap(find.byKey(const Key('suspended.tryAgain')));
    await settleAsync(tester);

    expect(find.text(SuspendedScreenState.unreachableNotice), findsOneWidget);
    expect(find.byKey(const Key('suspended.screen')), findsOneWidget);
  });

  testWidgets('SERVICE_SUSPENDED from the credit union signs out at once',
      (tester) async {
    store.config = await signer.sign();
    await pumpGate(tester);
    expect(find.byKey(const Key('login.title')), findsOneWidget);

    reportSuspended();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('suspended.screen')), findsOneWidget);
    expect(store.config, isNotNull);
  });
}
