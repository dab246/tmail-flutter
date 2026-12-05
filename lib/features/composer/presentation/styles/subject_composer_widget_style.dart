
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class SubjectComposerWidgetStyle {
  static const double space = 12;

  static Color cursorColor(BuildContext context) => context.colors.primary.main;
  static Color borderColor(BuildContext context) => context.colors.divider;

  static TextStyle hintTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody1(
    color: context.colors.text.secondary,
  );
  static TextStyle inputTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody1(
    color: context.colors.text.primary,
  );
}