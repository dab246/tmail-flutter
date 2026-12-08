
import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class FeedbackDraggableAttachmentItemWidgetStyle {
  static const double radius = 8;
  static const double iconSize = 24;
  static const double space = 12;
  static const double maxWidth = 300;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;

  static const EdgeInsetsGeometry padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

  static TextStyle labelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
  static TextStyle dotsLabelTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 12,
    color: context.colors.text.primary,
    fontWeight: FontWeight.w500,
  );

  static final List<BoxShadow> shadows = [
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.16),
      blurRadius: 96,
      offset: Offset.zero
    ),
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.12),
      blurRadius: 2,
      offset: Offset.zero
    ),
  ];
}