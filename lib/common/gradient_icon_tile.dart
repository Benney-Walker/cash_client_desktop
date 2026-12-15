import 'package:flutter/material.dart';

/// A small rounded square with an icon on the primary colour, used beside
/// card titles. Keeps its old name until the redesign's tidy-up stage.
class GradientIconTile extends StatelessWidget {
  const GradientIconTile({super.key, required this.icon, this.size = 28});

  final IconData icon;
  final double size;

  static const double _cornerRatio = 0.3;
  static const double _iconRatio = 0.58;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(size * _cornerRatio),
      ),
      child: Icon(icon, size: size * _iconRatio, color: scheme.onPrimary),
    );
  }
}
