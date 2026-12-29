import 'package:flutter/material.dart';

import 'app_info.dart';

/// The About card of Settings: the credit union this computer is set up
/// for, and the app's version. The build number and the server address
/// aren't shown (Ben, 29 December 2026).
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.appInfo});

  final AppInfo appInfo;

  static const double _iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final creditUnion = appInfo.creditUnionName;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (creditUnion.isNotEmpty)
                Text(
                  creditUnion,
                  key: const Key('settings.creditUnion'),
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              Text(
                appInfo.appVersionLabel,
                key: const Key('settings.version'),
                style: creditUnion.isEmpty
                    ? textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)
                    : textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Icon(
          Icons.account_balance_outlined,
          size: _iconSize,
          color: scheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
