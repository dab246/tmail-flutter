
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class DefaultDraggableTagWidgetStyle {
  static const double radius = 10;
  static const double avatarIconSize = 24;
  static const double avatarLabelFontSize = 12;

  static Color deleteIconColor(BuildContext context) => context.colors.primary.contrastText;
  static Color backgroundColor(BuildContext context) => context.colors.primary.main;

  static const EdgeInsetsGeometry padding = EdgeInsets.symmetric(horizontal: 6, vertical: 3);
  static const EdgeInsetsGeometry labelPadding = EdgeInsets.symmetric(horizontal: 8);

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.primary.contrastText,
    fontSize: 17,
    fontWeight: FontWeight.normal
  );
}