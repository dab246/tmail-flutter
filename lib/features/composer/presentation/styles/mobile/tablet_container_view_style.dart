
import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:flutter/material.dart';

class TabletContainerViewStyle {
  static const double radius = 28;
  static const double elevation = 16;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static final Color outSideBackgroundColor = FixedColors.shadow.withValues(alpha: 0.38);
  static Color keyboardToolbarBackgroundColor(BuildContext context) => context.colors.background.defaultColor;

  static EdgeInsetsGeometry getMargin(
    BuildContext context,
    ResponsiveUtils responsiveUtils
  ) {
    if (responsiveUtils.isTablet(context)) {
      return const EdgeInsetsDirectional.all(24);
    } else {
      return const EdgeInsetsDirectional.symmetric(vertical: 24);
    }
  }

  static double getWidth(
    BuildContext context,
    ResponsiveUtils responsiveUtils
  ) {
    final currentWidth = responsiveUtils.getSizeScreenWidth(context);
    if (responsiveUtils.isTablet(context)) {
      return currentWidth;
    } else {
      return currentWidth * 0.7;
    }
  }
}