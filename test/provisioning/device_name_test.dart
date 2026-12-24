import 'package:cash_client_desktop/provisioning/device_name.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('is the computer name with the platform', () {
    expect(deviceNameFor('FRONT-DESK-PC'), 'FRONT-DESK-PC (Windows)');
    expect(deviceNameFor('  TELLER-2  '), 'TELLER-2 (Windows)');
  });

  test('is the platform alone when the name is blank', () {
    expect(deviceNameFor(''), 'Windows');
    expect(deviceNameFor('   '), 'Windows');
  });

  test("reads this computer's name", () {
    expect(readWindowsDeviceName(),
        anyOf(equals('Windows'), endsWith(' (Windows)')));
  });
}
