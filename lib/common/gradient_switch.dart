import 'package:flutter/material.dart';

import 'mark_text_colour.dart';

/// A [Switch] in the design's colours: when on, a black track with a yellow
/// knob in light mode, and a yellow track with a black knob in dark mode.
/// Keeps its old name until the redesign's tidy-up stage.
class GradientSwitch extends StatelessWidget {
  const GradientSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Switch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: scheme.primary,
      activeThumbColor: markTextColour(context),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.transparent
            : null,
      ),
    );
  }
}
