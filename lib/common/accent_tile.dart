import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A yellow rounded square with a black icon, the same in light and dark
/// mode (for example the credit union on setup, and each branch).
class AccentTile extends StatelessWidget {
  const AccentTile({super.key, required this.icon, this.size = 44});

  final IconData icon;
  final double size;

  static const double _cornerRatio = 0.23;
  static const double _iconRatio = 0.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(size * _cornerRatio),
      ),
      child: Icon(icon, size: size * _iconRatio, color: AppColors.onAccent),
    );
  }
}
