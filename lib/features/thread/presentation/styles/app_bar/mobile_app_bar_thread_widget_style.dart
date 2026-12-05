
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/thread/domain/model/filter_message_option.dart';

class MobileAppBarThreadWidgetStyle {
  static const double buttonMaxWidth = 80;
  static const double titleOffset = 180;
  static const double height = 52;
  static const double actionIconSize = 20;

  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color actionIconColor(BuildContext context) => context.colors.text.secondary;
  static Color actionIconActiveColor(BuildContext context) => context.colors.primary.main;

  static EdgeInsetsGeometry getPadding(
    BuildContext context,
    ResponsiveUtils responsiveUtils,
  ) {
    if (responsiveUtils.isPortraitMobile(context) ||
        responsiveUtils.isLandscapeTablet(context)) {
      return const EdgeInsets.symmetric(horizontal: 16);
    } else {
      return const EdgeInsets.symmetric(horizontal: 32);
    }
  }

  static const EdgeInsetsGeometry mailboxMenuPadding = EdgeInsets.all(5);
  static const EdgeInsetsGeometry titlePadding = EdgeInsets.symmetric(horizontal: 16);

  static TextStyle emailCounterTitleStyle(BuildContext context) => ThemeUtils.textStyleBodyBody2(
    color: context.colors.text.secondary,
  );
  static TextStyle titleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 21,
    color: context.colors.text.primary,
    fontWeight: FontWeight.bold,
  );
  static Color getFilterButtonColor(BuildContext context, FilterMessageOption option) {
    return option == FilterMessageOption.all
      ? context.colors.text.secondary
      : context.colors.primary.main;
  }
}