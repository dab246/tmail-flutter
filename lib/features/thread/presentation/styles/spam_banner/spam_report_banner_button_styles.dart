
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class SpamReportBannerButtonStyles {
  static const double padding = 8;
  static const double paddingIcon = 4;
  static const double borderRadius = 10;
  static const double labelTextSize = 16;
  static const double iconSize = 20;
  static Color backgroundColor(BuildContext context) => context.colors.background.defaultColor;
  static Color positiveButtonTextColor(BuildContext context) => context.colors.primary.main;
  static Color negativeButtonTextColor(BuildContext context) => context.colors.error.main;
}