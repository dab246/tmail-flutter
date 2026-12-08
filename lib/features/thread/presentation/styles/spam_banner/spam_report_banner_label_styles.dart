
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class SpamReportBannerLabelStyles {
  static const double iconSize = 24;
  static const double labelTextSize = 16;
  static const double space = 8;
  static Color labelTextColor(BuildContext context) => context.colors.text.secondary;
  static Color highlightLabelTextColor(BuildContext context) => context.colors.primary.main;
}