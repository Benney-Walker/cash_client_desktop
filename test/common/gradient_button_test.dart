import 'package:cash_client_desktop/common/gradient_button.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpButton(WidgetTester tester, VoidCallback? onPressed) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: GradientButton(
                onPressed: onPressed,
                child: const Text('Sign in'),
              ),
            ),
          ),
        ),
      );

  testWidgets('calls onPressed when tapped', (tester) async {
    var taps = 0;
    await pumpButton(tester, () => taps++);

    await tester.tap(find.text('Sign in'));

    expect(taps, 1);
  });

  testWidgets('ignores taps while unavailable', (tester) async {
    await pumpButton(tester, null);

    await tester.tap(find.text('Sign in'), warnIfMissed: false);

    expect(tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse);
  });

  testWidgets('keeps the 48dp minimum height', (tester) async {
    await pumpButton(tester, () {});

    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(AppTheme.minTouchTarget),
    );
  });

  testWidgets('is a solid button in the primary colour', (tester) async {
    await pumpButton(tester, () {});

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(FilledButton),
        matching: find.byType(Material),
      ).first,
    );
    expect(material.color, AppTheme.light.colorScheme.primary);
  });
}
