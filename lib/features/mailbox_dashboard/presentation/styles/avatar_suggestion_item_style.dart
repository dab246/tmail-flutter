
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AvatarSuggestionItemStyle {
  static const double iconSize = 40;
  static const double iconBorderSize = 1.0;

  static Color iconColor(BuildContext context) => context.colors.background.defaultColor;
  static Color iconBorderColor(BuildContext context) => context.colors.divider;

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 16,
    fontWeight: FontWeight.w600
  );
}