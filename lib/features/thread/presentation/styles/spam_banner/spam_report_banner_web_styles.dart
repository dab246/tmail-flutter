import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class SpamReportBannerWebStyles {
  static const double borderRadius = 12;
  static Color backgroundColor(BuildContext context) => context.bannerBackgroundColor(context.colors.action.selected.withValues(alpha: 0.12));

  static const EdgeInsetsGeometry bannerPadding = EdgeInsetsDirectional.symmetric(
    horizontal: 16,
    vertical: 8);
  static const EdgeInsetsGeometry bannerMargin = EdgeInsetsDirectional.only(
    end: 16,
    bottom: 8);
}