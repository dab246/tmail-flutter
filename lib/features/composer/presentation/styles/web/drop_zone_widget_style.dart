import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/composer/presentation/styles/web/bottom_bar_composer_widget_style.dart';

class DropZoneWidgetStyle {
  static const double space = 20;
  static const double borderWidth = 2;
  static const double radius = 16;

  static const List<double> dashSize = [6, 3];

  static Color backgroundColor(BuildContext context) => context.colors.background.defaultColor.withValues(alpha: 0.7);
  static Color borderColor(BuildContext context) => context.colors.primary.main;

  static const EdgeInsetsGeometry padding = EdgeInsets.all(20);
  static const EdgeInsetsGeometry margin = EdgeInsetsDirectional.only(
    bottom: BottomBarComposerWidgetStyle.height,
    start: 8,
    end: 8,
    top: 8
  );

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 22,
    fontWeight: FontWeight.w600
  );
}