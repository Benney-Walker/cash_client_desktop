import 'package:flutter/material.dart';

import '../settings/app_info.dart';
import 'provisioning_controller.dart';
import 'suspended_screen_state.dart';

/// Shown while Bynex Labs has suspended this computer's credit union
/// (option X1, CASH_CLIENT_DESKTOP.md section 33): the sign-in screen's
/// gradient panel with the credit union's name, and on the right why
/// staff can't sign in, with "Try again". Staff are signed out; the
/// computer keeps its setup.
class SuspendedScreen extends StatefulWidget {
  const SuspendedScreen({
    super.key,
    required this.provisioning,
    required this.appInfo,
    required this.creditUnionName,
  });

  final ProvisioningController provisioning;
  final AppInfo appInfo;
  final String creditUnionName;

  @override
  State<SuspendedScreen> createState() => SuspendedScreenState();
}
