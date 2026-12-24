import 'dart:io';

/// Reads the name this computer registers under. Replaced in tests.
typedef ReadDeviceName = String Function();

/// What the company backend shows for this computer in the credit union's
/// device list. Owner decision, 24 December 2026: the computer's name and
/// the platform, such as "FRONT-DESK-PC (Windows)".
const String devicePlatformLabel = 'Windows';

/// This computer's name, as Windows knows it, with the platform.
String readWindowsDeviceName() {
  String computerName;
  try {
    computerName = Platform.localHostname;
  } on Exception {
    // The backend needs a name, and setup shouldn't fail over a label, so
    // the platform alone is sent instead.
    computerName = '';
  }
  return deviceNameFor(computerName);
}

/// "[computerName] (Windows)", or just "Windows" when the name is blank.
String deviceNameFor(String computerName) {
  final name = computerName.trim();
  if (name.isEmpty) {
    return devicePlatformLabel;
  }
  return '$name ($devicePlatformLabel)';
}
