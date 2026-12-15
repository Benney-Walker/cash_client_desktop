import 'package:flutter/material.dart';

/// The top of a details pane: the name in 22 px bold, with a status pill
/// (or anything else) at the right.
class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.title,
    this.trailing,
    this.titleKey,
  });

  final String title;
  final Widget? trailing;
  final Key? titleKey;

  static const double _titleSize = 22;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            key: titleKey,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: _titleSize,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          trailing,
        ],
      ],
    );
  }
}
