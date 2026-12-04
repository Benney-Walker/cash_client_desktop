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

  test('the device ID is a stable hash, whatever the case', () async {
    final first = await hashDeviceId('3F2504E0-4F89-11D3-9A0C-0305E82C3301');
    final second = await hashDeviceId('3f2504e0-4f89-11d3-9a0c-0305e82c3301');

    expect(first, second);
    expect(first, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(first, isNot(contains('3f2504e0')));
  });
}
