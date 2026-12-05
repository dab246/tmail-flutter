import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AttachmentItemComposerWidgetStyle {
  static const double radius = 8;
  static const double iconSize = 20;
  static const double space = 8;
  static const double deleteIconSize = 18;
  static const double deleteIconRadius = 10;
  static const double width = 260;

  static Color borderColor(BuildContext context) => context.colors.border.main;
  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color deleteIconColor(BuildContext context) => context.colors.text.icon;

  static const EdgeInsetsGeometry padding = EdgeInsetsDirectional.all(8);
  static const EdgeInsetsGeometry deleteIconPadding = EdgeInsetsDirectional.all(3);
  static const EdgeInsetsGeometry progressLoadingPadding = EdgeInsetsDirectional.only(top: 8);

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 14,
    color: context.colors.text.primary,
    fontWeight: FontWeight.w500,
  );
  static TextStyle dotsLabelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 12,
    color: context.colors.text.primary,
    fontWeight: FontWeight.w500,
  );
  static TextStyle sizeLabelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 11,
    color: context.colors.text.secondary,
    fontWeight: FontWeight.w500,
  );
}