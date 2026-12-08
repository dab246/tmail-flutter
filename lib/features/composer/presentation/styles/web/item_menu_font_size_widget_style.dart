
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class ItemMenuFontSizeWidgetStyle {
  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.text.primary,
  );

  static const EdgeInsetsGeometry selectIconPadding = EdgeInsetsDirectional.only(start: 12);
}