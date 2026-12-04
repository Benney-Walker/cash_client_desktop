import 'package:flutter/material.dart';

import '../app/app_services.dart';
import '../settings/app_info.dart';
import '../settings/theme_controller.dart';
import '../shell/sidebar_controller.dart';
import 'provisioning_controller.dart';
import 'provisioning_gate_state.dart';

/// Builds the services for a credit union backend. Replaced in tests.
typedef ConnectServices = AppServices Function(String backendBaseUrl);

/// Shows first-run setup until this computer has a verified config, then
/// the credit union's app; goes back to setup if Bynex Labs releases the
/// computer (CASH_CLIENT_DESKTOP.md section 31).
class ProvisioningGate extends StatefulWidget {
  const ProvisioningGate({
    super.key,
    required this.provisioning,
    required this.theme,
    required this.sidebar,
    required this.appInfo,
    this.connect = AppServices.connect,
  });

  final ProvisioningController provisioning;
  final ThemeController theme;
  final SidebarController sidebar;
  final AppInfo appInfo;
  final ConnectServices connect;

  @override
  State<ProvisioningGate> createState() => ProvisioningGateState();
}
