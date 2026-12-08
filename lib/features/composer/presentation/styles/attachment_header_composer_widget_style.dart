import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AttachmentHeaderComposerWidgetStyle {
  static const double space = 8;
  static const double iconSize = 20;
  static const double sizeLabelRadius = 12;

  static Color iconColor(BuildContext context) => context.colors.text.secondary;
  static Color sizeLabelBackground(BuildContext context) => context.colors.primary.main;
  static Color borderColor(BuildContext context) => context.colors.divider;

  static const EdgeInsetsGeometry sizeLabelPadding = EdgeInsetsDirectional.symmetric(horizontal: 5, vertical: 2);
  static const EdgeInsetsGeometry padding = EdgeInsetsDirectional.all(8);

  static TextStyle labelTextSize(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 13,
    color: context.colors.text.secondary,
    fontWeight: FontWeight.w500
  );
  static TextStyle sizeLabelTextSize(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 12,
    color: context.colors.primary.contrastText,
    fontWeight: FontWeight.w500
  );
}