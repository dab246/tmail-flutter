
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class SelectionWebAppBarThreadWidgetStyle {
  static const double height = 56;
  static const double iconSize = 20;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color iconColor(BuildContext context) => context.colors.text.secondary;

  static EdgeInsetsGeometry getPadding(BuildContext context, ResponsiveUtils responsiveUtils) {
    if (responsiveUtils.isMobile(context) || responsiveUtils.isTabletLarge(context)) {
      return const EdgeInsets.symmetric(horizontal: 16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 24);
    }
  }

  static TextStyle emailCounterStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: context.colors.text.secondary,
  );
}