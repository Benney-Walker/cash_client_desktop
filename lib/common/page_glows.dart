import 'package:flutter/material.dart';

/// The plain page colour behind ordinary content such as the sign-in form
/// and Settings. The glows it used to draw were removed in the redesign;
/// it keeps its name until the redesign's tidy-up stage.
class PageGlows extends StatelessWidget {
  const PageGlows({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: Theme.of(context).colorScheme.surface);
  }
}
