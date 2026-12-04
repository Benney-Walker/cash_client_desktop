import 'package:flutter/services.dart';

/// Formats the setup code as it's typed: capitals, groups of four joined by
/// dashes (`K7MQ-3XWP-9HDA`). Spaces, dashes and anything that isn't a
/// letter or digit are dropped; the backend ignores case, spaces and
/// dashes anyway (spec section 3).
class SetupCodeFormatter extends TextInputFormatter {
  const SetupCodeFormatter();

  static const int groupLength = 4;
  static const int groupCount = 3;
  static const int codeLength = groupLength * groupCount;

  /// Letters and digits only, in capitals, at most [codeLength].
  static String compact(String text) {
    final kept = text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    return kept.length > codeLength ? kept.substring(0, codeLength) : kept;
  }

  /// [compact], with a dash after every [groupLength] characters.
  static String grouped(String text) {
    final compacted = compact(text);
    final buffer = StringBuffer();
    for (var index = 0; index < compacted.length; index++) {
      if (index > 0 && index % groupLength == 0) {
        buffer.write('-');
      }
      buffer.write(compacted[index]);
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = grouped(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
