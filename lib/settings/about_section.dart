import 'package:flutter/material.dart';

import '../common/ruled_rows.dart';
import 'about_row.dart';
import 'app_info.dart';

/// The version, the credit union and the server, with a hairline between
/// each.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.appInfo});

  final AppInfo appInfo;

  @override
  Widget build(BuildContext context) {
    return RuledRows(
      children: [
        AboutRow(
          key: const Key('settings.version'),
          label: 'Version',
          value: appInfo.versionLabel,
        ),
        if (appInfo.creditUnionName.isNotEmpty)
          AboutRow(
            key: const Key('settings.creditUnion'),
            label: 'Credit union',
            value: appInfo.creditUnionName,
          ),
        AboutRow(
          key: const Key('settings.server'),
          label: 'Server',
          value: appInfo.serverLabel,
        ),
      ],
    );
  }
}
