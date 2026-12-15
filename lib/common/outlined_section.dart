import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A bordered box with a 17 px bold heading inside it, used for the
/// cards of the redesign (for example the account and the form on
/// Transactions).
class OutlinedSection extends StatelessWidget {
  const OutlinedSection({
    super.key,
    required this.title,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 16),
    this.trailing,
  });

  final String title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Shown at the right of the heading, such as a button or a pill.
  final Widget? trailing;

  static const double _titleSize = 17;
  static const double _gapAfterTitle = 12;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final trailing = this.trailing;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: _titleSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: _gapAfterTitle),
          child,
        ],
      ),
    );
  }
}
