
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/material.dart';

class QuotasBannerStyles {
  static const double iconPadding = 16;
  static const double iconSize = 32;
  static const double titleTextSize = 15;
  static const double borderRadius = 8;

  static Color messageTextColor(BuildContext context) => context.colors.text.secondary;
  static Color backgroundColor(BuildContext context) => context.bannerBackgroundColor(context.colors.divider);

  static const FontWeight messageFontWeight = FontWeight.w400;

  static TextStyle titleTextStyle(BuildContext context) => ThemeUtils.textStyleInter500().copyWith(
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: 0.0,
    color: context.colors.text.primary,
  );
  static TextStyle subTitleTextStyle(BuildContext context) => ThemeUtils.textStyleInter400.copyWith(
    fontSize: 13,
    height: 16 / 13,
    letterSpacing: 0.0,
    color: context.colors.text.secondary,
  );
  static TextStyle manageStorageButtonTextStyle(BuildContext context) => ThemeUtils.textStyleInter700().copyWith(
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.0,
    color: context.colors.primary.main,
  );

  static const EdgeInsetsGeometry bannerPadding = EdgeInsetsDirectional.only(
    start: 16,
    end: 40,
    top: 12,
    bottom: 12,
  );
  static EdgeInsetsGeometry getBannerMargin(
    BuildContext context,
    ResponsiveUtils responsiveUtils
  ) {
    if (PlatformInfo.isWeb) {
      if (responsiveUtils.isDesktop(context)) {
        return const EdgeInsetsDirectional.only(end: 16, bottom: 8);
      } else if (responsiveUtils.isTablet(context)) {
        return const EdgeInsetsDirectional.only(bottom: 8, start: 24, end: 24);
      } else {
        return const EdgeInsetsDirectional.only(bottom: 8, start: 12, end: 12);
      }
    } else {
      if (responsiveUtils.isPortraitTablet(context)) {
        return const EdgeInsetsDirectional.only(bottom: 8, start: 32, end: 32);
      } else {
        return const EdgeInsetsDirectional.only(bottom: 8, start: 16, end: 16);
      }
    }
  }
}