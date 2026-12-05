import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class EmptyMailboxDialogOverlayStyles {
  static const double width = 300;
  static const double radius = 16;
  static const double closeButtonIconSize = 28;
  static const double space = 12;
  static const double buttonSpace = 9;
  static const double buttonRadius = 8;
  static const double elevation = 8;

  static const EdgeInsetsGeometry margin = EdgeInsetsDirectional.only(start: 12);
  static const EdgeInsetsGeometry padding = EdgeInsets.all(12);
  static const EdgeInsetsGeometry iconPadding = EdgeInsets.zero;
  static const EdgeInsetsGeometry buttonPadding = EdgeInsets.symmetric(vertical: 8, horizontal: 12);
  static const EdgeInsetsGeometry emptyButtonPadding = EdgeInsetsDirectional.symmetric(vertical: 2, horizontal: 5);

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color closeButtonColor(BuildContext context) => context.colors.text.icon;
  static Color cancelButtonColor(BuildContext context) => context.colors.background.defaultColor;
  static Color emptyButtonColor(BuildContext context) => context.colors.primary.main;
  static const Color emptyButtonBackground = Colors.transparent;
  static Color get shadowColor => FixedColors.shadow.withValues(alpha: 0.38);

  static TextStyle titleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.bold,
    color: context.colors.text.primary,
  );
  static TextStyle messageTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: context.colors.text.primary,
  );
  static TextStyle buttonTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: context.colors.text.primary,
  );
  static TextStyle cleanButtonTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontWeight: FontWeight.w400,
    fontSize: 13,
    color: context.colors.primary.contrastText,
  );
}