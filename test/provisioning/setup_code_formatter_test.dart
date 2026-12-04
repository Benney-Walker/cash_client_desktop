import 'package:cash_client_desktop/provisioning/setup_code_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('capitals in groups of four, dashes between', () {
    expect(SetupCodeFormatter.grouped('k7mq3xwp9hda'), 'K7MQ-3XWP-9HDA');
    expect(SetupCodeFormatter.grouped('k7mq 3xwp-9hda'), 'K7MQ-3XWP-9HDA');
    expect(SetupCodeFormatter.grouped('k7m'), 'K7M');
    expect(SetupCodeFormatter.grouped('k7mq3'), 'K7MQ-3');
  });

  test('anything past twelve letters and digits is dropped', () {
    expect(SetupCodeFormatter.compact('K7MQ-3XWP-9HDA-EXTRA'), 'K7MQ3XWP9HDA');
  });

  test('formats as the code is typed', () {
    const formatter = SetupCodeFormatter();
    final result = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: 'k7mq3x'),
    );

    expect(result.text, 'K7MQ-3X');
    expect(result.selection.baseOffset, result.text.length);
  });
}
