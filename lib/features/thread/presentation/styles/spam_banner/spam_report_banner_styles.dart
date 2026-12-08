import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class SpamReportBannerStyles {
  static const double padding = 12;
  static const double borderRadius = 12;
  static const double space = 8;
  static Color backgroundColor(BuildContext context) => context.bannerBackgroundColor(context.colors.action.selected.withValues(alpha: 0.12));
}