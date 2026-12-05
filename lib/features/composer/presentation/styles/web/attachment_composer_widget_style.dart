import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';

class AttachmentComposerWidgetStyle {
  static const double maxHeight = 150;
  static const double listItemSpace = 8;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;

  static const EdgeInsetsGeometry listItemPadding = EdgeInsetsDirectional.symmetric(vertical: 8, horizontal: 16);

  static final List<BoxShadow> shadow = [
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.08),
      blurRadius: 24
    ),
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.08),
      blurRadius: 2
    ),
  ];
}