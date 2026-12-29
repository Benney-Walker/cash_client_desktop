import 'package:package_info_plus/package_info_plus.dart';

import '../config/app_config.dart';

/// What the About card shows: the installed version, and the credit union
/// and backend this computer is set up for.
class AppInfo {
  const AppInfo({
    required this.version,
    required this.buildNumber,
    required this.apiBaseUrl,
    this.creditUnionName = '',
  });

  /// Reads the version from the installed app, so it always matches the
  /// build rather than a value someone had to remember to update.
  static Future<AppInfo> load() async {
    String version = '';
    String buildNumber = '';
    try {
      final package = await PackageInfo.fromPlatform();
      version = package.version;
      buildNumber = package.buildNumber;
    } catch (_) {
      // Shown as "Unknown" rather than stopping the app from starting.
    }
    return AppInfo(
      version: version,
      buildNumber: buildNumber,
      apiBaseUrl: AppConfig.apiBaseUrl,
    );
  }

  static const _appName = 'Cash Client';

  final String version;
  final String buildNumber;
  final String apiBaseUrl;

  /// Empty until this computer is set up.
  final String creditUnionName;

  /// The same version, for the credit union in this computer's config.
  AppInfo forCreditUnion({required String name, required String serverUrl}) =>
      AppInfo(
        version: version,
        buildNumber: buildNumber,
        apiBaseUrl: serverUrl,
        creditUnionName: name,
      );

  /// For example "1.0.0 (build 1)".
  String get versionLabel {
    if (version.isEmpty) return 'Unknown';
    if (buildNumber.isEmpty) return version;
    return '$version (build $buildNumber)';
  }

  /// For Settings: "Cash Client 1.0.0", without the build number.
  String get appVersionLabel =>
      version.isEmpty ? _appName : '$_appName $version';
}
