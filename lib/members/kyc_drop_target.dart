import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import 'kyc_drop_target_state.dart';

/// Lets files be dragged onto [builder]'s area from Explorer or Finder.
/// [builder] gets whether a drag is over the area, to show it will accept
/// the drop.
class KycDropTarget extends StatefulWidget {
  const KycDropTarget({
    super.key,
    required this.onDropped,
    required this.builder,
  });

  final ValueChanged<List<XFile>> onDropped;
  final Widget Function(BuildContext context, bool hovering) builder;

  @override
  State<KycDropTarget> createState() => KycDropTargetState();
}
