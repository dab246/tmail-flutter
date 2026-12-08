import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class RecipientSuggestionItemWidgetStyle {
  static const double radius = 20;
  static const double selectedIconSize = 24;

  static const EdgeInsetsGeometry suggestionDuplicatedMargin = EdgeInsets.all(8.0);
  static const EdgeInsetsGeometry labelPadding = EdgeInsets.symmetric(horizontal: 16.0);

  static TextStyle nameTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 16,
    fontWeight: FontWeight.normal
  );
  static TextStyle nameHighlightTextStyle(BuildContext context) => nameTextStyle(context).copyWith(
    fontWeight: FontWeight.bold
  );
  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.secondary,
    fontSize: 13,
    fontWeight: FontWeight.normal
  );
  static TextStyle labelHighlightTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 13,
    fontWeight: FontWeight.bold
  );
}