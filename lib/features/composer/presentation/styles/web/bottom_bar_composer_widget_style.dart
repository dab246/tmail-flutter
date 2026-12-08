
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class BottomBarComposerWidgetStyle {
  static const double iconRadius = 8;
  static const double space = 10;
  static const double sendButtonSpace = 12;
  static const double iconSize = 24;
  static const double sendButtonRadius = 60;
  static const double sendButtonIconSpace = 10;
  static const double sendButtonHeight = 46;
  static const double sendButtonMinWidth = 129;
  static const double height = 70;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color iconColor(BuildContext context) => context.colors.text.secondary;
  static Color sendButtonBackgroundColor(BuildContext context) => context.colors.primary.main;
  static Color selectedIconColor(BuildContext context) => context.colors.primary.main;
  static Color disabledIconColor(BuildContext context) => context.colors.text.icon;
  static Color selectedBackgroundColor(BuildContext context) => context.colors.action.selected;

  static const EdgeInsetsGeometry padding = EdgeInsetsDirectional.symmetric(horizontal: 32);
  static const EdgeInsetsGeometry iconPadding = EdgeInsetsDirectional.all(5);
  static const EdgeInsetsGeometry sendButtonPadding = EdgeInsetsDirectional.symmetric(horizontal: 11);
  static const EdgeInsetsGeometry richTextIconPadding = EdgeInsetsDirectional.all(2);
  static const EdgeInsetsGeometry popupItemPadding = EdgeInsetsDirectional.symmetric(horizontal: 12);

  static TextStyle sendButtonTextStyle(BuildContext context) => ThemeUtils.textStyleHeadingHeadingSmall().copyWith(
    color: context.colors.primary.contrastText,
    letterSpacing: -0.41,
  );
  static TextStyle popupItemTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody3(
    color: context.colors.text.primary,
  );
}