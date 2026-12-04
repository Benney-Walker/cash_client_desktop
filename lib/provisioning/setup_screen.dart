import 'package:flutter/material.dart';

import '../settings/app_info.dart';
import 'provisioning_controller.dart';
import 'setup_screen_state.dart';

/// First-run setup (option U1, CASH_CLIENT_DESKTOP.md section 31): the
/// sign-in screen's gradient panel on the left, and on the right the setup
/// code, then which credit union this computer now belongs to.
class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.provisioning,
    required this.appInfo,
  });

  final ProvisioningController provisioning;
  final AppInfo appInfo;

  @override
  State<SetupScreen> createState() => SetupScreenState();
}
