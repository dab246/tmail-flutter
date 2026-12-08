
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class TitleAppBarThreadWidgetStyle {
  static const EdgeInsetsGeometry padding = EdgeInsets.symmetric(vertical: 8, horizontal: 16);

  static TextStyle titleStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 21,
    color: context.colors.text.primary,
    fontWeight: FontWeight.w700,
  );
  static TextStyle filterOptionStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 11,
    color: context.colors.text.primary,
  );
}