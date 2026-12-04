import 'package:cash_client_desktop/provisioning/device_id_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads MachineGuid out of reg query output', () {
    const output = '\r\n'
        r'HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Cryptography'
        '\r\n'
        '    MachineGuid    REG_SZ    3f2504e0-4f89-11d3-9a0c-0305e82c3301\r\n'
        '\r\n';

    expect(
      machineGuidFromRegOutput(output),
      '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
    );
  });

  test('no MachineGuid line gives null', () {
    expect(machineGuidFromRegOutput(''), isNull);
    expect(
      machineGuidFromRegOutput('ERROR: The system was unable to find it.'),
      isNull,
    );
  });
}
