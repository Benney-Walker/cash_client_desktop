import 'dart:io';

import 'provisioning_store.dart';

/// Keeps the app ID and signed config as two small files in [folder]. On
/// Windows that's a machine-wide folder, so one setup serves every Windows
/// user of the computer (CASH_CLIENT_DESKTOP.md section 31).
class FileProvisioningStore implements ProvisioningStore {
  FileProvisioningStore(this.folder);

  static const String appIdFileName = 'app-id';
  static const String configFileName = 'config.jws';

  final Directory folder;

  File get _appIdFile =>
      File('${folder.path}${Platform.pathSeparator}$appIdFileName');

  File get _configFile =>
      File('${folder.path}${Platform.pathSeparator}$configFileName');

  @override
  Future<String?> readAppId() => _read(_appIdFile);

  @override
  Future<void> writeAppId(String appId) => _write(_appIdFile, appId);

  @override
  Future<String?> readConfig() => _read(_configFile);

  @override
  Future<void> writeConfig(String signedConfig) =>
      _write(_configFile, signedConfig);

  @override
  Future<void> deleteConfig() async {
    if (await _configFile.exists()) {
      await _configFile.delete();
    }
  }

  Future<String?> _read(File file) async {
    if (!await file.exists()) {
      return null;
    }
    final text = (await file.readAsString()).trim();
    return text.isEmpty ? null : text;
  }

  /// Writes a temporary file first and renames it over the old one, so a
  /// crash mid-write never leaves half a config behind.
  Future<void> _write(File file, String text) async {
    await folder.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(text, flush: true);
    await temporary.rename(file.path);
  }
}
