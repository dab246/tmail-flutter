import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AutoCompleteTagItemWebStyle {
  static const double labelPaddingHorizontal = 4.0;

  static const BorderRadius shapeBorderRadius = BorderRadius.all(Radius.circular(10.0));

  static Color collapsedBackgroundColor(BuildContext context) => context.colors.background.defaultColor;

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 17,
    fontWeight: FontWeight.w400
  );
  static TextStyle collapsedTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 17,
    fontWeight: FontWeight.w400
  );
}