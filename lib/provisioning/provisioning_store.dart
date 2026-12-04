/// Where this computer keeps its app ID and signed config.
abstract interface class ProvisioningStore {
  /// The app ID made on first launch, or null before that.
  Future<String?> readAppId();

  Future<void> writeAppId(String appId);

  /// The signed config exactly as received, or null before setup.
  Future<String?> readConfig();

  Future<void> writeConfig(String signedConfig);

  /// Forgets the config; the app ID stays (spec section 4, `RELEASED`).
  Future<void> deleteConfig();
}
