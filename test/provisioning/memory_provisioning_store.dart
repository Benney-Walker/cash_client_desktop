import 'dart:io';

import 'package:cash_client_desktop/provisioning/provisioning_store.dart';

/// Keeps the app ID and config in memory, for tests.
class MemoryProvisioningStore implements ProvisioningStore {
  MemoryProvisioningStore({this.appId, this.config});

  String? appId;
  String? config;
  bool failWrites = false;

  @override
  Future<String?> readAppId() async => appId;

  @override
  Future<void> writeAppId(String appId) async {
    if (failWrites) {
      throw const FileSystemException('disk full');
    }
    this.appId = appId;
  }

  @override
  Future<String?> readConfig() async => config;

  @override
  Future<void> writeConfig(String signedConfig) async {
    if (failWrites) {
      throw const FileSystemException('disk full');
    }
    config = signedConfig;
  }

  @override
  Future<void> deleteConfig() async {
    config = null;
  }
}
