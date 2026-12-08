
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class EmailViewBackButtonStyles {
  static const double offsetWidth = 270;

  static Color iconColor(BuildContext context) => context.colors.text.secondary;

  static const EdgeInsetsGeometry rtlPadding = EdgeInsetsDirectional.symmetric(horizontal: 8);

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody2(
    color: context.colors.text.secondary,
  );
}