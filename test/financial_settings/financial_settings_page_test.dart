import 'package:cash_client_desktop/financial_settings/financial_settings.dart';
import 'package:cash_client_desktop/financial_settings/financial_settings_page.dart';
import 'package:cash_client_desktop/loans/products_tab.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late FakeFinancialSettingsBackend backend;
  late FakeLoanBackend loans;

  Future<void> pumpPage(
    WidgetTester tester, {
    FakeFinancialSettingsBackend? settings,
  }) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    backend = settings ?? FakeFinancialSettingsBackend();
    loans = FakeLoanBackend();

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: FinancialSettingsPage(api: backend.api, loanApi: loans.api),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder key(String name) => find.byKey(Key(name));

  String fieldText(WidgetTester tester, String name) =>
      tester.widget<TextField>(
        find.descendant(of: key(name), matching: find.byType(TextField)),
      ).controller!.text;

  Future<void> tapKey(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.tap(key(name));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) =>
      tapKey(tester, 'feesAndLimits.save');

  group('Fees and limits', () {
    testWidgets('shows the settings and who changed them last',
        (tester) async {
      await pumpPage(tester);

      expect(fieldText(tester, 'feesAndLimits.fee'), '2.00');
      expect(fieldText(tester, 'feesAndLimits.minBalance'), '20.00');
      expect(fieldText(tester, 'feesAndLimits.dailyLimit'), '10000.00');
      expect(fieldText(tester, 'feesAndLimits.share'), '50.00');
      expect(fieldText(tester, 'feesAndLimits.firstDeposit'), '100.00');
      expect(fieldText(tester, 'feesAndLimits.months'), '3');
      expect(find.textContaining('by PC0012'), findsOneWidget);
    });

    testWidgets('saves every value with the version last read',
        (tester) async {
      await pumpPage(tester);

      await tapKey(tester, 'feesAndLimits.feeType.percentage');
      await tester.enterText(key('feesAndLimits.fee'), '1.5');
      await tester.enterText(key('feesAndLimits.months'), '6');
      await save(tester);

      expect(backend.saves.single, {
        'initialShareAmount': 50.0,
        'minFirstDeposit': 100.0,
        'withdrawalMinBalance': 20.0,
        'withdrawalDailyLimit': 10000.0,
        'withdrawalFeeEnabled': true,
        'withdrawalFeeType': 'PERCENTAGE',
        'withdrawalFeeValue': 1.5,
        'loanMinMembershipMonths': 6,
        'version': 4,
      });
      expect(key('feesAndLimits.saved'), findsOneWidget);
      expect(find.textContaining('by PC0001'), findsOneWidget);
      expect(fieldText(tester, 'feesAndLimits.fee'), '1.50');
    });

    testWidgets('turning the fee off still sends its type and value',
        (tester) async {
      await pumpPage(tester);

      await tapKey(tester, 'feesAndLimits.feeEnabled.off');
      await save(tester);

      expect(backend.saves.single['withdrawalFeeEnabled'], isFalse);
      expect(backend.saves.single['withdrawalFeeType'], 'FLAT');
      expect(backend.saves.single['withdrawalFeeValue'], 2.0);
    });

    testWidgets('settings never saved start blank, with nothing picked',
        (tester) async {
      FinancialSettings? saved;
      final settings = FakeFinancialSettingsBackend()
        ..settings = FakeFinancialSettingsBackend.unsetJson();
      backend = settings;
      loans = FakeLoanBackend();
      tester.view.physicalSize = const Size(1400, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: FinancialSettingsPage(
            api: settings.api,
            loanApi: loans.api,
            onSaved: (value) => saved = value,
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(key('feesAndLimits.notSet'), findsOneWidget);
      expect(fieldText(tester, 'feesAndLimits.dailyLimit'), '');
      expect(fieldText(tester, 'feesAndLimits.months'), '');

      await save(tester);
      expect(key('feesAndLimits.feeEnabledMissing'), findsOneWidget);
      expect(find.text('Enter an amount, like 20 or 20.50'), findsWidgets);
      expect(settings.saves, isEmpty);

      await tapKey(tester, 'feesAndLimits.feeEnabled.on');
      await save(tester);
      expect(key('feesAndLimits.feeEnabledMissing'), findsNothing);
      expect(key('feesAndLimits.feeTypeMissing'), findsOneWidget);

      await tapKey(tester, 'feesAndLimits.feeType.percentage');
      for (final (field, value) in [
        ('fee', '1.5'),
        ('minBalance', '20'),
        ('dailyLimit', '10000'),
        ('share', '50'),
        ('firstDeposit', '100'),
        ('months', '3'),
      ]) {
        await tester.enterText(key('feesAndLimits.$field'), value);
      }
      await save(tester);

      expect(settings.saves.single['withdrawalFeeEnabled'], isTrue);
      expect(settings.saves.single['withdrawalFeeType'], 'PERCENTAGE');
      expect(settings.saves.single['version'], 1);
      expect(saved?.configured, isTrue);
      expect(key('feesAndLimits.notSet'), findsNothing);
    });

    testWidgets('with no fee chosen, the unpicked type goes as a fixed 0',
        (tester) async {
      await pumpPage(
        tester,
        settings: FakeFinancialSettingsBackend()
          ..settings = FakeFinancialSettingsBackend.unsetJson(),
      );

      await tapKey(tester, 'feesAndLimits.feeEnabled.off');
      for (final (field, value) in [
        ('minBalance', '20'),
        ('dailyLimit', '10000'),
        ('share', '50'),
        ('firstDeposit', '100'),
        ('months', '0'),
      ]) {
        await tester.enterText(key('feesAndLimits.$field'), value);
      }
      await save(tester);

      expect(backend.saves.single['withdrawalFeeEnabled'], isFalse);
      expect(backend.saves.single['withdrawalFeeType'], 'FLAT');
      expect(backend.saves.single['withdrawalFeeValue'], 0.0);
    });

    testWidgets('values are checked before they are sent', (tester) async {
      await pumpPage(tester);

      await tapKey(tester, 'feesAndLimits.feeType.percentage');
      await tester.enterText(key('feesAndLimits.fee'), '150');
      await tester.enterText(key('feesAndLimits.dailyLimit'), '0');
      await tester.enterText(key('feesAndLimits.firstDeposit'), '40');
      await tester.enterText(key('feesAndLimits.months'), '700');
      await save(tester);

      expect(find.text("Can't be more than 100%"), findsOneWidget);
      expect(find.text('Must be more than 0'), findsOneWidget);
      expect(find.text("Can't be less than the share amount"), findsOneWidget);
      expect(find.text('Months: 0 to 600'), findsOneWidget);
      expect(backend.saves, isEmpty);
    });

    testWidgets('someone else saving first offers a reload', (tester) async {
      await pumpPage(tester);
      backend.settings =
          FakeFinancialSettingsBackend.settingsJson(feeValue: 3, version: 5);

      await tester.enterText(key('feesAndLimits.fee'), '2.50');
      await save(tester);

      expect(find.textContaining('Someone else changed the settings'),
          findsOneWidget);

      await tapKey(tester, 'feesAndLimits.reload');

      expect(backend.reads, 2);
      expect(key('feesAndLimits.saveError'), findsNothing);
      expect(fieldText(tester, 'feesAndLimits.fee'), '3.00');
    });

    testWidgets("the backend's own refusal is explained", (tester) async {
      await pumpPage(
        tester,
        settings: FakeFinancialSettingsBackend()
          ..saveAnswer = (
            400,
            errorBody(400, "The minimum first deposit can't be less than "
                'the initial share amount',
                code: 'MIN_FIRST_DEPOSIT_BELOW_SHARE_AMOUNT'),
          ),
      );

      await save(tester);

      expect(
        find.text("The minimum first deposit can't be less than the share "
            'amount.'),
        findsOneWidget,
      );
    });

    testWidgets("says so while the backend doesn't offer the settings",
        (tester) async {
      final settings = FakeFinancialSettingsBackend(offered: false);
      await pumpPage(tester, settings: settings);

      expect(find.textContaining("doesn't offer the financial settings yet"),
          findsOneWidget);

      settings.offered = true;
      await tapKey(tester, 'feesAndLimits.retry');

      expect(fieldText(tester, 'feesAndLimits.fee'), '2.00');
    });
  });

  group('Loan products', () {
    Future<void> openProducts(WidgetTester tester) =>
        tapKey(tester, 'financialSettings.tab.products');

    testWidgets('shows a product and lets the Manager edit it',
        (tester) async {
      await pumpPage(tester);
      await openProducts(tester);

      await tapKey(tester, 'products.item.1');
      expect(find.text('24% a year (flat)'), findsOneWidget);
      expect(find.text('1 needed'), findsOneWidget);
      expect(key('products.item.2'), findsOneWidget);

      await tapKey(tester, 'products.edit');
      await tester.enterText(key('productForm.rate'), '26.5');
      await tapKey(tester, 'productForm.save');

      expect(loans.posts, ['PUT /api/v1/loan-products/1']);
      expect(loans.lastBody('/loan-products/1')!['interestRatePercent'], 26.5);
      expect(key('products.done'), findsOneWidget);
    });

    testWidgets('a new product is checked before it is sent', (tester) async {
      await pumpPage(tester);
      await openProducts(tester);
      await tapKey(tester, 'products.add');

      await tester.enterText(key('productForm.name'), 'Market women');
      await tester.enterText(key('productForm.rate'), '20');
      await tester.enterText(key('productForm.term'), '400');
      await tester.enterText(key('productForm.min'), '1000');
      await tester.enterText(key('productForm.max'), '500');
      await tapKey(tester, 'productForm.save');

      expect(find.text('Months: 1 to 360'), findsOneWidget);
      expect(find.text("Can't be less than the smallest loan"), findsOneWidget);
      expect(loans.posts, isEmpty);

      await tester.enterText(key('productForm.term'), '6');
      await tester.enterText(key('productForm.max'), '3000');
      await tapKey(tester, 'productForm.save');

      expect(loans.posts, ['POST /api/v1/loan-products']);
      expect(find.text('Market women added.'), findsOneWidget);
    });
  });

  testWidgets('the products list without manager rights is read only',
      (tester) async {
    final loanBackend = FakeLoanBackend();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: ProductsTab(
          api: loanBackend.api,
          isManager: false,
          onChanged: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(key('products.item.1'));
    await tester.pumpAndSettle();

    expect(key('products.add'), findsNothing);
    expect(key('products.edit'), findsNothing);
  });

  group('FinancialSettings.fromJson', () {
    test('reads a percentage fee in hundredths', () {
      final settings = FinancialSettings.fromJson(
        FakeFinancialSettingsBackend.settingsJson(
            feeType: 'PERCENTAGE', feeValue: 1.25),
      )!;

      expect(settings.withdrawalFeePercentage, isTrue);
      expect(settings.withdrawalFeeHundredths, 125);
      expect(settings.toUpdateJson()['withdrawalFeeValue'], 1.25);
      expect(settings.updatedBy, 'PC0012');
    });

    test('settings never saved read with no fee choices', () {
      final settings = FinancialSettings.fromJson(
          FakeFinancialSettingsBackend.unsetJson())!;

      expect(settings.configured, isFalse);
      expect(settings.withdrawalFeeEnabled, isNull);
      expect(settings.withdrawalFeePercentage, isNull);
    });

    test('a backend without the configured flag counts as set', () {
      final settings = FinancialSettings.fromJson(
          FakeFinancialSettingsBackend.settingsJson()..remove('configured'))!;

      expect(settings.configured, isTrue);
    });

    test('set settings must carry both fee choices', () {
      expect(
        FinancialSettings.fromJson(FakeFinancialSettingsBackend.settingsJson()
          ..['withdrawalFeeEnabled'] = null),
        isNull,
      );
    });

    test('an unknown fee type or a missing version is not read', () {
      expect(
        FinancialSettings.fromJson(
            FakeFinancialSettingsBackend.settingsJson(feeType: 'TIERED')),
        isNull,
      );
      expect(
        FinancialSettings.fromJson(
            FakeFinancialSettingsBackend.settingsJson()..remove('version')),
        isNull,
      );
    });
  });
}
