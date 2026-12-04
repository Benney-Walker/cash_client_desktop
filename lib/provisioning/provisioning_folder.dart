import 'dart:io';

/// The folder under the company's name where setup is kept.
const String provisioningSubfolder = r'Bynex Labs\Cash Client';

const String _writeProbeName = '.write-test';

/// Picks where this computer's setup lives.
///
/// Windows: `%ProgramData%\Bynex Labs\Cash Client`, shared by every Windows
/// user of the PC (the installer makes it writable for them). If it can't be
/// written, for example after an "Install for me only" setup without
/// administrator rights, it falls back to the user's own
/// `%APPDATA%\Bynex Labs\Cash Client`.
///
/// macOS (developer builds only): `~/Library/Application Support/Cash Client`.
Future<Directory> provisioningFolder() async {
  final environment = Platform.environment;
  if (Platform.isWindows) {
    final shared = Directory(
      '${environment['ProgramData'] ?? r'C:\ProgramData'}\\$provisioningSubfolder',
    );
    if (await _isWritable(shared)) {
      return shared;
    }
    final appData = environment['APPDATA'] ?? '';
    return Directory('$appData\\$provisioningSubfolder');
  }
  final home = environment['HOME'] ?? '';
  return Directory('$home/Library/Application Support/Cash Client');
}

Future<bool> _isWritable(Directory folder) async {
  try {
    await folder.create(recursive: true);
    final probe = File('${folder.path}\\$_writeProbeName');
    await probe.writeAsString('ok', flush: true);
    await probe.delete();
    return true;
  } on FileSystemException {
    return false;
  }
}
