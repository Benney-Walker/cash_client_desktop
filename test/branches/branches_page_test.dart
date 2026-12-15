import 'package:cash_client_desktop/branches/branches_page.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_branch_backend.dart';

void main() {
  late FakeBranchBackend backend;

  setUp(() => backend = FakeBranchBackend());

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: BranchesPage(api: backend.api)),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('branches.add')));
    await tester.pumpAndSettle();
  }

  Future<void> fillIn(WidgetTester tester, String name, String location) async {
    await tester.enterText(find.byKey(const Key('addBranch.name')), name);
    await tester.enterText(
      find.byKey(const Key('addBranch.location')),
      location,
    );
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('addBranch.submit')));
    await tester.pumpAndSettle();
  }

  testWidgets('lists every branch by name', (tester) async {
    await pumpPage(tester);

    expect(find.text('Branches'), findsOneWidget);
    expect(find.text('Prestea'), findsOneWidget);
    expect(find.text('Tarkwa'), findsOneWidget);
    // Cards read left to right, then down (chosen design 18 C).
    final prestea = tester.getTopLeft(find.text('Prestea'));
    final tarkwa = tester.getTopLeft(find.text('Tarkwa'));
    final presteaFirst = prestea.dy < tarkwa.dy ||
        (prestea.dy == tarkwa.dy && prestea.dx < tarkwa.dx);
    expect(presteaFirst, isTrue);
  });

  testWidgets('adds a branch, then shows it in the list', (tester) async {
    await pumpPage(tester);
    await openDialog(tester);

    await fillIn(tester, '  Bogoso  ', ' Bogoso, Western Region ');
    await submit(tester);

    expect(backend.addBodies.single, {
      'name': 'Bogoso',
      'location': 'Bogoso, Western Region',
    });
    expect(find.byKey(const Key('addBranch.dialog')), findsNothing);
    expect(find.text('Bogoso branch added.'), findsOneWidget);
    expect(find.text('Bogoso'), findsOneWidget);
    expect(find.byKey(const Key('branches.justAdded')), findsOneWidget);
  });

  testWidgets('both fields are needed', (tester) async {
    await pumpPage(tester);
    await openDialog(tester);

    await submit(tester);

    expect(find.text('Enter the branch name.'), findsOneWidget);
    expect(find.text('Enter where the branch is.'), findsOneWidget);
    expect(backend.addBodies, isEmpty);
  });

  testWidgets('a name already listed is caught before sending',
      (tester) async {
    await pumpPage(tester);
    await openDialog(tester);

    await fillIn(tester, 'tarkwa', 'Tarkwa');
    await submit(tester);

    expect(find.text('A branch with this name already exists.'),
        findsOneWidget);
    expect(backend.addBodies, isEmpty);
  });

  testWidgets("the backend's refusal is shown as it is", (tester) async {
    backend.addStatus = 409;
    await pumpPage(tester);
    await openDialog(tester);

    await fillIn(tester, 'Bogoso', 'Bogoso');
    await submit(tester);

    expect(find.byKey(const Key('addBranch.error')), findsOneWidget);
    expect(find.text('A branch with this name already exists.'),
        findsOneWidget);
    expect(find.byKey(const Key('addBranch.dialog')), findsOneWidget);
  });

  testWidgets('a lost connection says the result is unclear',
      (tester) async {
    backend.dropAddConnection = true;
    await pumpPage(tester);
    await openDialog(tester);

    await fillIn(tester, 'Bogoso', 'Bogoso');
    await submit(tester);

    expect(
      find.textContaining("it isn't clear whether the branch was added"),
      findsOneWidget,
    );
    expect(tester.widget<TextFormField>(
      find.byKey(const Key('addBranch.name')),
    ).enabled, isTrue);
  });

  testWidgets('cancel adds nothing', (tester) async {
    await pumpPage(tester);
    await openDialog(tester);

    await fillIn(tester, 'Bogoso', 'Bogoso');
    await tester.tap(find.byKey(const Key('addBranch.cancel')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('addBranch.dialog')), findsNothing);
    expect(backend.addBodies, isEmpty);
    expect(find.text('Bogoso'), findsNothing);
  });

  testWidgets('a list that fails to load offers to try again',
      (tester) async {
    backend.listStatus = 500;
    await pumpPage(tester);

    expect(find.byKey(const Key('branches.error')), findsOneWidget);

    backend.listStatus = 200;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Tarkwa'), findsOneWidget);
  });
}
