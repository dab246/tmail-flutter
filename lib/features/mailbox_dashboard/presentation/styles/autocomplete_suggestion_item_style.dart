
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AutocompleteSuggestionItemStyle {
  static const double space = 10;

  static const EdgeInsetsGeometry padding = EdgeInsets.symmetric(vertical: 10, horizontal: 12);

  static TextStyle displayNameTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 16,
    fontWeight: FontWeight.normal
  );
  static TextStyle emailAddressNameTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.secondary,
    fontSize: 13,
    fontWeight: FontWeight.normal
  );
}