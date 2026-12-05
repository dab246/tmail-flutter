import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class AttachmentProgressLoadingComposerWidgetStyle {
  static const double height = 2;
  static const double radius = 1;

  static Color backgroundColor(BuildContext context) => context.colors.action.selected;
  static Color progressColor(BuildContext context) => context.colors.primary.main;
}