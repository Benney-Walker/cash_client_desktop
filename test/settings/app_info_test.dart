import 'package:cash_client_desktop/settings/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AppInfo info({
    String version = '1.2.0',
    String buildNumber = '7',
    String apiBaseUrl = 'https://api.test.example',
  }) =>
      AppInfo(
        version: version,
        buildNumber: buildNumber,
        apiBaseUrl: apiBaseUrl,
      );

  test('shows the version with its build number', () {
    expect(info().versionLabel, '1.2.0 (build 7)');
  });

  test('leaves out a missing build number', () {
    expect(info(buildNumber: '').versionLabel, '1.2.0');
  });

  test('says Unknown when the version could not be read', () {
    expect(info(version: '', buildNumber: '').versionLabel, 'Unknown');
  });

  test('Settings shows the app name and version without the build', () {
    expect(info().appVersionLabel, 'Cash Client 1.2.0');
    expect(info(version: '').appVersionLabel, 'Cash Client');
  });

  test('takes the credit union and server from the config', () {
    final configured = info(apiBaseUrl: '').forCreditUnion(
      name: 'Tarkwa Credit Union',
      serverUrl: 'https://api.tarkwacu.com',
    );

    expect(configured.creditUnionName, 'Tarkwa Credit Union');
    expect(configured.apiBaseUrl, 'https://api.tarkwacu.com');
    expect(configured.versionLabel, '1.2.0 (build 7)');
  });
}
