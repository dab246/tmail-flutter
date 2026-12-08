
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AttachmentListItemWidgetStyle {
  static const double iconSize = 44;
  static const double space = 8;
  static const double downloadIconSize = 24;
  static const double fileTitleBottomSpace = 4;

  static const EdgeInsetsGeometry contentPadding = EdgeInsetsDirectional.all(12);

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
    fontSize: 12,
    color: context.colors.text.secondary,
    fontWeight: FontWeight.normal,
  );
}