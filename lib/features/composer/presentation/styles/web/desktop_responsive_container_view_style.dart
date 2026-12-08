
import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/composer/presentation/styles/composer_style.dart';

class DesktopResponsiveContainerViewStyle {
  static const double radius = 28;
  static const double margin = 20;
  static const double elevation = 16;
  static const double normalScreenMaxWidth = ComposerStyle.normalWidth;
  static const double normalScreenMaxHeight = ComposerStyle.normalHeight;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static final Color outSideBackgroundColor = FixedColors.shadow.withValues(alpha: 0.38);
}