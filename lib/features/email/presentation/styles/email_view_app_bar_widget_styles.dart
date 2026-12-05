
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/icon_utils.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:flutter/material.dart';

class EmailViewAppBarWidgetStyles {
  static const double bottomBorderWidth = 0.5;
  static const double height = 52;
  static const double radius = 20;
  static double buttonIconSize = IconUtils.defaultIconSize;
  static const double deleteButtonIconSize = 20;
  static double? heightIOS(BuildContext context, ResponsiveUtils responsiveUtils) {
    if (responsiveUtils.isLandscapeMobile(context)) {
      return 60;
    } else {
      return null;
    }
  }
  static Color bottomBorderColor(BuildContext context) => context.colors.divider;
  static Color backgroundColor(BuildContext context) => context.colors.background.paper;
  static Color iconColor(BuildContext context) => context.colors.text.secondary;

  static EdgeInsetsGeometry paddingIOS(BuildContext context, ResponsiveUtils responsiveUtils) {
    if (responsiveUtils.isLandscapeMobile(context)) {
      return EdgeInsets.zero;
    } else if (responsiveUtils.isPortraitTablet(context) || responsiveUtils.isLandscapeTablet(context)) {
      return const EdgeInsetsDirectional.only(
        top: 40,
        start: 12,
        end: 12,
        bottom: 4,
      );
    } else {
      return const EdgeInsetsDirectional.only(start: 12, end: 12, bottom: 4);
    }
  }

  static const EdgeInsetsGeometry mobilePadding =
      EdgeInsetsDirectional.only(start: 8, end: 12);
  static const EdgeInsetsGeometry padding =
      EdgeInsetsDirectional.symmetric(horizontal: 16);
}