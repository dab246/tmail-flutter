import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class DropdownButtonFontSizeWidgetStyle {
  static const double borderWidth = 0.5;
  static const double radius = 8;
  static const double height = 40;
  static const double labelRadius = 4;
  static const double space = 4;

  static Color borderColor(BuildContext context) => context.colors.border.main;
  static Color labelBackgroundColor(BuildContext context) => context.colors.background.defaultColor;

  static const EdgeInsetsGeometry padding = EdgeInsets.all(4);
  static const EdgeInsetsGeometry labelPadding = EdgeInsets.symmetric(horizontal: 16);

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.text.secondary
  );
}