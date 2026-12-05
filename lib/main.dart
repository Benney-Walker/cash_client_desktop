import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'config/app_config.dart';
import 'provisioning/config_verifier.dart';
import 'provisioning/credit_union_config.dart';
import 'provisioning/device_id_reader.dart';
import 'provisioning/file_provisioning_store.dart';
import 'provisioning/provisioning_api.dart';
import 'provisioning/provisioning_controller.dart';
import 'provisioning/provisioning_exception.dart';
import 'provisioning/provisioning_folder.dart';
import 'provisioning/provisioning_gate.dart';
import 'provisioning/status_check_scheduler.dart';
import 'settings/app_info.dart';
import 'settings/theme_controller.dart';
import 'settings/theme_mode_store.dart';
import 'shell/sidebar_controller.dart';
import 'shell/sidebar_state_store.dart';

export 'app/cash_client_app.dart';

Future<void> main() async {
  // Preferences and package info use platform channels, which need the
  // binding first.
  WidgetsFlutterBinding.ensureInitialized();

  // Read the saved light/dark choice and sidebar state before the first
  // frame, so the app doesn't open one way and then change.
  final theme = ThemeController(PrefsThemeModeStore());
  final sidebar = SidebarController(PrefsSidebarStateStore());
  final (_, _, appInfo) =
      await (theme.load(), sidebar.load(), AppInfo.load()).wait;

  // Which credit union this computer belongs to (CASH_CLIENT_DESKTOP.md
  // sections 31 and 33). Reading the stored setup is quick; the status
  // check with the company backend then runs in the background.
  final provisioning = ProvisioningController(
    api: ProvisioningApi(
      baseUrl: AppConfig.companyBackendUrl,
      client: http.Client(),
    ),
    store: FileProvisioningStore(await provisioningFolder()),
    verifier: _verifierFromBuild(),
    readDeviceId: readWindowsDeviceId,
    developerConfig: AppConfig.apiBaseUrl.isEmpty
        ? null
        : const CreditUnionConfig.developer(
            creditUnionName: AppConfig.creditUnionName,
            backendBaseUrl: AppConfig.apiBaseUrl,
          ),
  );
  await provisioning.start();
  // After the first check: every 30 minutes, when the window comes back and
  // when the PC wakes (Company Backend doc, Part 3.6). Runs for the life
  // of the app.
  StatusCheckScheduler(provisioning: provisioning).start();

  runApp(ProvisioningGate(
    provisioning: provisioning,
    theme: theme,
    sidebar: sidebar,
    appInfo: appInfo,
  ));
}

/// Null when the build has no usable public key; setup then explains that
/// this copy can't be set up.
ConfigVerifier? _verifierFromBuild() {
  try {
    return ConfigVerifier.fromBase64(
      publicKeyBase64: AppConfig.configPublicKey,
      keyId: AppConfig.configKeyId,
    );
  } on ProvisioningException {
    return null;
  }
}
