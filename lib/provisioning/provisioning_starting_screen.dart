import 'package:flutter/material.dart';

/// Shown for the moment it takes to read this computer's stored setup.
class ProvisioningStartingScreen extends StatelessWidget {
  const ProvisioningStartingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: Key('setup.starting'),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
