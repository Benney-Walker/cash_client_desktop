import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';

import 'kyc_drop_target.dart';

/// The state of [KycDropTarget].
class KycDropTargetState extends State<KycDropTarget> {
  bool _hovering = false;

  void _setHovering(bool value) {
    if (_hovering != value) setState(() => _hovering = value);
  }

  @override
  Widget build(BuildContext context) {
    return DropTarget(
      onDragEntered: (_) => _setHovering(true),
      onDragExited: (_) => _setHovering(false),
      onDragDone: (details) {
        _setHovering(false);
        widget.onDropped(details.files);
      },
      child: widget.builder(context, _hovering),
    );
  }
}
