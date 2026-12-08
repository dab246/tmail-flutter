import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class HiddenComposerItemStyle {
  static const double radius = 12;
  static const double elevation = 16;
  static const double width = 320;
  static const double height = 52;
  static const double space = 8;
  static const double iconSize = 24;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color iconColor(BuildContext context) => context.colors.text.disabled;

  static const EdgeInsetsGeometry padding = EdgeInsetsDirectional.symmetric(horizontal: 8);
}