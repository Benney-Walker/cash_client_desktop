import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';

import 'provisioning_exception.dart';
import 'provisioning_failure.dart';

/// Reads this computer's ID. Replaced in tests.
typedef ReadDeviceId = Future<String> Function();

const String _cryptographyKey = r'HKLM\SOFTWARE\Microsoft\Cryptography';
const String _machineGuidValue = 'MachineGuid';

/// Mixed into the hash, so the ID sent is only meaningful to Cash Client.
const String _deviceIdSalt = 'bynexlabs-cash-client:';

/// This computer's ID: a SHA-256 of Windows' `MachineGuid`, so the company
/// backend gets a stable ID without the raw Windows value. `MachineGuid`
/// is set when Windows is installed and survives app reinstalls.
///
/// Throws [ProvisioningException] (`deviceUnavailable`) when it can't be
/// read, including on macOS, where setup isn't supported (developer builds
/// use `API_BASE_URL` instead).
Future<String> readWindowsDeviceId() async {
  if (!Platform.isWindows) {
    throw const ProvisioningException(
      ProvisioningFailure.deviceUnavailable,
      detail: 'setup is only supported on Windows',
    );
  }
  final ProcessResult result;
  try {
    // /reg:64 reads the 64-bit registry view whatever the process is.
    result = await Process.run(
      'reg',
      ['query', _cryptographyKey, '/v', _machineGuidValue, '/reg:64'],
    );
  } on ProcessException catch (error) {
    throw ProvisioningException(
      ProvisioningFailure.deviceUnavailable,
      detail: error.toString(),
    );
  }
  final guid = machineGuidFromRegOutput('${result.stdout}');
  if (result.exitCode != 0 || guid == null) {
    throw const ProvisioningException(
      ProvisioningFailure.deviceUnavailable,
      detail: 'MachineGuid not found',
    );
  }
  return hashDeviceId(guid);
}

/// Pulls the value out of `reg query` output such as
/// `    MachineGuid    REG_SZ    3f2504e0-4f89-11d3-9a0c-0305e82c3301`.
String? machineGuidFromRegOutput(String output) {
  for (final line in const LineSplitter().convert(output)) {
    final words = line.trim().split(RegExp(r'\s+'));
    if (words.length == 3 &&
        words[0] == _machineGuidValue &&
        words[1] == 'REG_SZ' &&
        words[2].isNotEmpty) {
      return words[2];
    }
  }
  return null;
}

/// The lowercase hex SHA-256 of the salted, lowercased [machineGuid].
Future<String> hashDeviceId(String machineGuid) async {
  final hash = await Sha256().hash(
    utf8.encode('$_deviceIdSalt${machineGuid.trim().toLowerCase()}'),
  );
  return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}
