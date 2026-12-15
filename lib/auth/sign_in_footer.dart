import 'package:flutter/material.dart';

import '../settings/app_info.dart';

class SignInFooter extends StatelessWidget {
  const SignInFooter({super.key, required this.appInfo});

  final AppInfo appInfo;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Version ${appInfo.versionLabel} · Powered by Bynex Labs',
      key: const Key('login.footer'),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}
