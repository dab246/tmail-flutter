
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class AppBarComposerWidgetStyle {
  static const double height = 52;
  static const double iconSize = 20;
  static const double space = 8;

  static Color backgroundColor(BuildContext context) => context.colors.background.defaultColor;
  static Color iconColor(BuildContext context) => context.colors.text.primary;

  static const EdgeInsetsGeometry padding = EdgeInsetsDirectional.symmetric(horizontal: 24);
  static const EdgeInsetsGeometry iconPadding = EdgeInsetsDirectional.all(3);
}