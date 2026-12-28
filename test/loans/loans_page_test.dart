import 'package:cash_client_desktop/loans/loans_page.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late FakeLoanBackend backend;
  late FakeMemberBackend members;

  Future<void> pumpPage(
    WidgetTester tester, {
    bool admin = true,
    FakeLoanBackend? loans,
    String? scopeBranch,
  }) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    backend = loans ?? FakeLoanBackend();
    members = FakeMemberBackend()
      ..profiles['m-1'] = FakeMemberBackend.profileJson(id: 'm-1');
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: LoansPage(
          api: backend.api,
          memberApi: members.api,
          isManager: admin,
          scopeBranch: scopeBranch,
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Finder key(String name) => find.byKey(Key(name));

  Future<void> tapKey(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.tap(key(name));
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String tab) async {
    await tester.tap(key('loans.tab.$tab'));
    await tester.pumpAndSettle();
  }

  group('Applications', () {
    testWidgets('lists waiting applications with what each costs',
        (tester) async {
      await pumpPage(tester);

      expect(find.text('Applications (1)'), findsOneWidget);
      expect(key('loanApp.item.app-1'), findsOneWidget);
      await tapKey(tester, 'loanApp.item.app-1');

      expect(find.text('Kofi Mensah'), findsOneWidget); // guarantor, from the full read
      expect(tester.widget<Text>(find.descendant(
        of: key('loanApp.quote.toRepay'),
        matching: find.text('GH₵ 2,240.00'),
      )).data, 'GH₵ 2,240.00');
      expect(find.descendant(
        of: key('loanApp.quote.paidIn'),
        matching: find.text('GH₵ 1,960.00'),
      ), findsOneWidget);
    });

    testWidgets('approving confirms the payout, and can approve less',
        (tester) async {
      await pumpPage(tester);
      await tapKey(tester, 'loanApp.item.app-1');

      await tapKey(tester, 'loanApp.approve');
      expect(key('approveLoan.dialog'), findsOneWidget);
      expect(find.text('Approve and pay in GH₵ 1,960.00'), findsOneWidget);
      expect(find.textContaining('Savings 2004567'), findsOneWidget);

      await tester.enterText(key('approveLoan.amount'), '3000');
      await tester.pump();
      await tapKey(tester, 'approveLoan.confirm');
      expect(find.textContaining("Can't be more than"), findsOneWidget);
      expect(backend.posts, isEmpty);

      await tester.enterText(key('approveLoan.amount'), '1500');
      await tester.pump();
      expect(find.text('Approve and pay in GH₵ 1,470.00'), findsOneWidget);
      await tapKey(tester, 'approveLoan.confirm');

      expect(backend.posts,
          ['PATCH /api/v1/loan-applications/app-1/status']);
      expect(backend.lastBody('/status'),
          {'status': 'APPROVED', 'approvedAmount': 1500.0});
      expect(find.textContaining('GH₵ 1,500.00 approved'), findsOneWidget);
      expect(key('loanApp.item.app-1'), findsNothing);
    });

    testWidgets('approving the full amount sends no amount', (tester) async {
      await pumpPage(tester);
      await tapKey(tester, 'loanApp.item.app-1');
      await tapKey(tester, 'loanApp.approve');
      await tapKey(tester, 'approveLoan.confirm');

      expect(backend.lastBody('/status'), {'status': 'APPROVED'});
    });

    testWidgets('cancelling the confirmation sends nothing', (tester) async {
      await pumpPage(tester);
      await tapKey(tester, 'loanApp.item.app-1');
      await tapKey(tester, 'loanApp.approve');
      await tapKey(tester, 'approveLoan.cancel');

      expect(backend.posts, isEmpty);
    });

    testWidgets('reject sends a reason', (tester) async {
      await pumpPage(tester);
      await tapKey(tester, 'loanApp.item.app-1');
      await tapKey(tester, 'loanApp.reject');
      await tapKey(tester, 'reject.preset.0');
      await tapKey(tester, 'reject.confirm');

      expect(backend.lastBody('/status'), {
        'status': 'REJECTED',
        'reason': "The member can't afford the repayments.",
      });
      expect(key('loanApp.item.app-1'), findsNothing);
    });

    testWidgets("the backend's reason is shown when approving fails",
        (tester) async {
      final refusing = FakeLoanBackend()
        ..actionStatus = 409
        ..actionMessage = 'This member already has a loan being repaid';
      await pumpPage(tester, loans: refusing);
      await tapKey(tester, 'loanApp.item.app-1');
      await tapKey(tester, 'loanApp.approve');
      await tapKey(tester, 'approveLoan.confirm');

      expect(find.text('This member already has a loan being repaid.'),
          findsOneWidget);
      expect(key('loanApp.item.app-1'), findsOneWidget);
    });

    testWidgets('rejected applications show the reason', (tester) async {
      await pumpPage(tester);
      await tester.tap(key('loanApp.tab.rejected'));
      await tester.pumpAndSettle();
      await tapKey(tester, 'loanApp.item.app-2');

      expect(key('loanApp.reason'), findsOneWidget);
      expect(key('loanApp.approve'), findsNothing);
    });

    testWidgets('Agents see applications without Approve or Reject',
        (tester) async {
      await pumpPage(tester, admin: false);
      await tapKey(tester, 'loanApp.item.app-1');

      expect(key('loanApp.approve'), findsNothing);
      expect(key('loanApp.reject'), findsNothing);
      expect(key('loanApp.agentNote'), findsOneWidget);
    });
  });

  group('Active loans', () {
    testWidgets('lists the portfolio and opens a loan with installments',
        (tester) async {
      await pumpPage(tester);
      await openTab(tester, 'active');

      expect(key('activeLoans.item.loan-1'), findsOneWidget);
      expect(key('activeLoans.item.loan-2'), findsOneWidget);
      await tester.tap(key('activeLoans.overdueOnly'));
      await tester.pumpAndSettle();
      expect(key('activeLoans.item.loan-1'), findsNothing);
      expect(key('activeLoans.item.loan-2'), findsOneWidget);
      await tester.tap(key('activeLoans.overdueOnly'));
      await tester.pumpAndSettle();

      await tapKey(tester, 'activeLoans.item.loan-1');
      expect(key('loan.installment.1'), findsOneWidget);
      expect(key('loan.installment.2'), findsOneWidget);
      expect(find.text('GH₵ 1,866.65'), findsWidgets);
      expect(find.textContaining('GH₵ 373.33 on 2026-12-24'), findsOneWidget);
    });

    testWidgets("Agents see the branch chip only on Active loans",
        (tester) async {
      await pumpPage(tester, admin: false, scopeBranch: 'Tarkwa');
      expect(find.text('Tarkwa branch only'), findsNothing);

      await openTab(tester, 'active');
      expect(find.text('Tarkwa branch only'), findsOneWidget);
    });
  });

  testWidgets('Loans has no Products tab (moved to Financial settings)',
      (tester) async {
    await pumpPage(tester);

    expect(key('loans.tab.applications'), findsOneWidget);
    expect(key('loans.tab.active'), findsOneWidget);
    expect(key('loans.tab.products'), findsNothing);
  });
}
