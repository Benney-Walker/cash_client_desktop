import 'package:cash_client_desktop/common/gradient_switch.dart';
import 'package:cash_client_desktop/theme/app_colors.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<bool>> pumpSwitch(
    WidgetTester tester,
    bool value, {
    ThemeData? theme,
  }) async {
    final changes = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        home: Scaffold(
          body: Center(
            child: GradientSwitch(value: value, onChanged: changes.add),
          ),
        ),
      ),
    );
    return changes;
  }

  Switch materialSwitch(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch));

  testWidgets('is black with a yellow knob when on in light mode',
      (tester) async {
    await pumpSwitch(tester, true);

    expect(materialSwitch(tester).activeTrackColor, AppColors.lightPrimary);
    expect(materialSwitch(tester).activeThumbColor, AppColors.lightOnMark);
  });

  testWidgets('is yellow with a black knob when on in dark mode',
      (tester) async {
    await pumpSwitch(tester, true, theme: AppTheme.dark);

    expect(materialSwitch(tester).activeTrackColor, AppColors.darkPrimary);
    expect(materialSwitch(tester).activeThumbColor, AppColors.darkOnMark);
  });

  testWidgets('reports a tap as the opposite value', (tester) async {
    final changes = await pumpSwitch(tester, true);

    await tester.tap(find.byType(Switch));

    expect(changes, [false]);
  });
}
