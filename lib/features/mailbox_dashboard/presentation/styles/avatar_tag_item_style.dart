import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AvatarTagItemStyle {
  static const double iconSize = 24;
  static const double iconBorderSize = 0.21;

  static final Color iconBorderColor = FixedColors.shadow.withValues(alpha: 0.08);

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: FixedColors.onColored,
    fontSize: 8.57,
    fontWeight: FontWeight.w600
  );
}