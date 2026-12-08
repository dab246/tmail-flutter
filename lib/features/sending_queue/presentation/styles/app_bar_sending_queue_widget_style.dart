
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AppBarSendingQueueWidgetStyle {
  static const double height = 52;
  static const double leadingRadius = 15;
  static const double space = 8;
  static const double trailingSize = 50;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color iconColor(BuildContext context) => context.colors.primary.main;

  static const EdgeInsetsGeometry leadingPadding = EdgeInsetsDirectional.only(start: 8);
  static const EdgeInsetsGeometry selectIconPadding = EdgeInsets.symmetric(horizontal: 10, vertical: 5);

  static EdgeInsetsGeometry getPaddingAppBarByResponsiveSize(double width) {
    if (ResponsiveUtils.isMatchedMobileWidth(width)) {
      return const EdgeInsets.symmetric(horizontal: 10);
    } else {
      return const EdgeInsets.symmetric(horizontal: 24);
    }
  }

  static TextStyle countStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 17,
    color: context.colors.primary.main
  );
  static TextStyle labelStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 21,
    color: context.colors.text.primary,
    fontWeight: FontWeight.bold
  );
}