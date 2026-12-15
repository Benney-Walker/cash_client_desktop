import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The letter colour for the "CC" mark and initials badges, which sit on the
/// theme's primary colour: yellow on black in light mode, black on yellow in
/// dark mode.
Color markTextColour(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
        ? AppColors.lightOnMark
        : AppColors.darkOnMark;
