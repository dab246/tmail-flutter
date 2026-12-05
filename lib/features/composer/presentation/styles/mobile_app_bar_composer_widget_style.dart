
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class MobileAppBarComposerWidgetStyle {
  static const double height = 56;
  static const double iconSize = 24;
  static const double space = 4;
  static const double sendButtonIconSize = 30;
  static const double richTextIconSize = 28;
  // Widest collapsible action incl. spacing (Drive/Image: 4 + 40).
  static const double actionSlotWidth = 44;
  // Space + Send (36) + space + More (34).
  static const double trailingReservedWidth = 80;

  static Color backgroundColor(BuildContext context) => context.colors.background.defaultColor;
  static Color iconColor(BuildContext context) => context.colors.text.secondary;
  static Color popupItemIconColor(BuildContext context) => context.colors.text.secondary;
  static Color selectedBackgroundColor(BuildContext context) => context.colors.action.selected;
  static Color selectedIconColor(BuildContext context) => context.colors.primary.main;

  static const EdgeInsetsGeometry padding = EdgeInsetsDirectional.symmetric(horizontal: 12);
  static const EdgeInsetsGeometry iconPadding = EdgeInsetsDirectional.all(3);
  static const EdgeInsetsGeometry richTextIconPadding = EdgeInsetsDirectional.all(5);
  static const EdgeInsetsGeometry popupItemPadding = EdgeInsetsDirectional.symmetric(horizontal: 12);

  static TextStyle popupItemTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody3(
    color: context.colors.text.primary,
  );
}