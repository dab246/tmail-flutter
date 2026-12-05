import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AutocompleteTagItemStyle {
  static const double radius = 10;
  static const double space = 4;
  static const double deleteIconSize = 24;

  static Color backgroundColor(BuildContext context) => context.colors.background.defaultColor.withValues(alpha: 0.08);

  static const EdgeInsetsGeometry margin = EdgeInsetsDirectional.only(end: 8);
  static const EdgeInsetsGeometry padding = EdgeInsetsDirectional.only(start: 8, end: 4, top: 4, bottom: 4);

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 17,
    fontWeight: FontWeight.normal
  );
}