
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/composer/presentation/styles/composer_style.dart';

class RecipientComposerWidgetStyle {
  static const double deleteRecipientFieldIconSize = 20;
  static const double space = 8;
  static const double enableBorderRadius = 10;
  static const double suggestionsBoxElevation = 20.0;
  static const double suggestionsBoxRadius = 20;
  static const double suggestionsBoxMaxHeight = 300;
  static const double suggestionBoxWidth = 300;
  static const double suggestionBoxItemHeight = ComposerStyle.suggestionItemHeight;
  // Less room than this after the last chip moves the input to its own line,
  // so it always stays easy to click.
  static const double minTextFieldWidth = 100;
  static const double tagSpacing = 8;

  static const Duration suggestionDebounceDuration = Duration(milliseconds: 150);

  static Color borderColor(BuildContext context) => context.colors.divider;
  static Color deleteRecipientFieldIconColor(BuildContext context) => context.colors.text.icon;
  static Color enableBorderColor(BuildContext context) => context.colors.primary.main;
  static Color suggestionsBoxBackgroundColor(BuildContext context) => context.colors.background.paper;
  static Color cursorColor(BuildContext context) => context.colors.primary.main;

  static const EdgeInsetsGeometry deleteRecipientFieldIconPadding = EdgeInsetsDirectional.all(3);
  static const EdgeInsetsGeometry prefixButtonPadding = EdgeInsetsDirectional.symmetric(vertical: 3, horizontal: 5);
  static const EdgeInsetsGeometry labelMargin = EdgeInsetsDirectional.only(top: 16);
  static const EdgeInsetsGeometry recipientMargin = EdgeInsetsDirectional.only(top: 12);
  static const EdgeInsetsGeometry enableRecipientButtonMargin = EdgeInsetsDirectional.only(top: 10);

  static TextStyle prefixButtonTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 24 / 15,
    letterSpacing: -0.01,
    decoration: TextDecoration.underline,
    decorationColor: context.colors.text.secondary,
    color: context.colors.text.secondary,
  );
  static TextStyle inputTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody1(
    color: context.colors.text.primary,
  );
  static TextStyle prefixLabelTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody1(
    color: context.colors.text.secondary,
  );
}