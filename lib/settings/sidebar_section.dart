import 'package:flutter/material.dart';

import '../common/brand_switch.dart';
import '../shell/sidebar_controller.dart';

/// The Sidebar card of Settings: whether the app reopens with the sidebar
/// open or closed as it was left.
class SidebarSection extends StatelessWidget {
  const SidebarSection({super.key, required this.sidebar});

  final SidebarController sidebar;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: sidebar,
      // The whole row toggles the switch, not just the knob, and screen
      // readers hear the label and the switch as one control.
      builder: (context, _) => MergeSemantics(
        child: ListTile(
          key: const Key('settings.rememberSidebar'),
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Remember open or closed',
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Reopen with the sidebar as you left it',
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          trailing: BrandSwitch(
            value: sidebar.remember,
            onChanged: sidebar.setRemember,
          ),
          onTap: () => sidebar.setRemember(!sidebar.remember),
        ),
      ),
    );
  }
}
