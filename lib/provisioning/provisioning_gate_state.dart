import 'package:flutter/material.dart';

import '../app/app_services.dart';
import '../app/cash_client_app.dart';
import 'provisioning_gate.dart';
import 'provisioning_phase.dart';
import 'provisioning_starting_screen.dart';
import 'setup_app.dart';
import 'setup_screen.dart';
import 'suspended_screen.dart';

/// Keeps one set of [AppServices] for the configured backend, and closes
/// it (signing out) when the computer is released or its backend changes.
class ProvisioningGateState extends State<ProvisioningGate> {
  AppServices? _services;
  String? _servicesUrl;

  @override
  void initState() {
    super.initState();
    widget.provisioning.addListener(_onProvisioningChanged);
    _syncServices();
  }

  @override
  void didUpdateWidget(ProvisioningGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.provisioning != widget.provisioning) {
      oldWidget.provisioning.removeListener(_onProvisioningChanged);
      widget.provisioning.addListener(_onProvisioningChanged);
      _syncServices();
    }
  }

  @override
  void dispose() {
    widget.provisioning.removeListener(_onProvisioningChanged);
    super.dispose();
  }

  void _onProvisioningChanged() {
    setState(_syncServices);
  }

  /// Services exist only while the computer is ready, and always for the
  /// config's current backend.
  void _syncServices() {
    final provisioning = widget.provisioning;
    final config = provisioning.config;
    final wantedUrl = provisioning.phase == ProvisioningPhase.ready
        ? config?.backendBaseUrl
        : null;
    if (wantedUrl == _servicesUrl) {
      return;
    }
    _services?.close();
    _services = wantedUrl == null
        ? null
        : widget.connect(wantedUrl, provisioning.markSuspended);
    _servicesUrl = wantedUrl;
  }

  @override
  Widget build(BuildContext context) {
    final provisioning = widget.provisioning;
    final services = _services;
    final config = provisioning.config;
    if (provisioning.phase == ProvisioningPhase.ready &&
        services != null &&
        config != null) {
      return CashClientApp(
        key: ValueKey(config.backendBaseUrl),
        sessions: services.sessions,
        profile: services.profile,
        apis: services.apis,
        lock: services.lock,
        theme: widget.theme,
        sidebar: widget.sidebar,
        appInfo: widget.appInfo.forCreditUnion(
          name: config.creditUnionName,
          serverUrl: config.backendBaseUrl,
        ),
        creditUnionName: config.creditUnionName,
        passwordResetUrl: config.passwordResetUrl,
      );
    }
    final Widget home = switch (provisioning.phase) {
      ProvisioningPhase.starting => const ProvisioningStartingScreen(),
      ProvisioningPhase.suspended when config != null => SuspendedScreen(
          provisioning: provisioning,
          appInfo: widget.appInfo,
          creditUnionName: config.creditUnionName,
        ),
      _ => SetupScreen(provisioning: provisioning, appInfo: widget.appInfo),
    };
    return SetupApp(theme: widget.theme, home: home);
  }
}
