/// Build-time settings, passed with `--dart-define`.
///
/// ```
/// flutter run -d windows --dart-define=API_BASE_URL=http://localhost:8080
/// ```
///
/// Nothing here can be changed in the app. A release build carries the
/// company backend's address and public key; each computer then gets its
/// credit union's backend from the signed config at first-run setup
/// (CASH_CLIENT_DESKTOP.md section 31).
abstract final class AppConfig {
  /// A credit union backend for developers only. When set, the app skips
  /// first-run setup and talks to this server directly (project doc "New
  /// feature", Builds). Release builds leave it empty and get the address
  /// from the signed config instead.
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// The company (Bynex Labs) backend that sets up each computer and tells
  /// it which credit union's backend to use.
  static const companyBackendUrl =
      String.fromEnvironment('COMPANY_BACKEND_URL');

  /// The company's Ed25519 public key (the 32-byte raw key, base64), shipped
  /// in the build so a fake server can't swap in its own key. Every config
  /// is checked against it.
  static const configPublicKey = String.fromEnvironment('CONFIG_PUBLIC_KEY');

  /// The id of [configPublicKey]; a config signed with another key is
  /// refused.
  static const configKeyId = String.fromEnvironment(
    'CONFIG_KEY_ID',
    defaultValue: 'bynex-config-1',
  );

  /// The credit union's name for a developer build with [apiBaseUrl].
  /// Release builds take the name from the signed config instead.
  static const creditUnionName = String.fromEnvironment(
    'CREDIT_UNION_NAME',
    defaultValue: 'Cash Client',
  );

  /// Where the Collectors map gets its tiles. OpenStreetMap by default
  /// (owner decision 24 November 2026): free, no key, fine for a few office
  /// staff under its usage policy, which needs the credit below. A keyed
  /// provider (MapTiler, Stadia) can be set at build time with
  /// `--dart-define=MAP_TILE_URL=...` and `MAP_ATTRIBUTION=...`.
  static const mapTileUrl = String.fromEnvironment(
    'MAP_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );

  static const mapAttribution = String.fromEnvironment(
    'MAP_ATTRIBUTION',
    defaultValue: '© OpenStreetMap contributors',
  );

  /// Sent with tile requests, as OpenStreetMap's policy asks, so the app
  /// can be identified.
  static const mapUserAgentPackage = 'com.bynexlabs.cash_client_desktop';
}
