import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AdvancedSearchInputFormStyle {
  static TextStyle inputTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody3(
    color: context.colors.text.primary,
  );

  static const double inputFieldBorderRadius = 10;
  static const double inputFieldBorderWidth = 1;
  static const double inputFieldHeight = 40;
  static const double labelMaxWidth = 112;
  static const double labelSpace = 12;

  static Color inputFieldBorderColor(BuildContext context) => context.colors.divider;
  static Color inputFieldBackgroundColor(BuildContext context) => context.colors.background.paper;
}
