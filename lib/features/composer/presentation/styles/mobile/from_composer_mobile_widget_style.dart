import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class FromComposerMobileWidgetStyle {
  static const double space = 8.0;
  static const double identityButtonHeight = 32.0;

  static const EdgeInsetsGeometry identityButtonInkWellPadding = EdgeInsets.symmetric(vertical: 8.0);
  static const EdgeInsetsGeometry identityButtonPadding = EdgeInsets.only(
    top: 4,
    bottom: 4,
    left: 8,
  );

  static const BorderRadius identityButtonInkWellBorderRadius = BorderRadius.all(Radius.circular(10));
  static BoxDecoration identityButtonDecoration(BuildContext context) => BoxDecoration(
    borderRadius: const BorderRadius.all(Radius.circular(10)),
    color: context.colors.background.defaultColor,
  );
  static Border border(BuildContext context) => Border(
    bottom: BorderSide(
      color: context.colors.divider,
      width: 1,
    )
  );

  static TextStyle prefixTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: context.colors.text.secondary
  );
  static TextStyle buttonTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.text.primary,
    overflow: TextOverflow.ellipsis,
  );
  static TextStyle buttonSubTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.text.secondary,
    overflow: TextOverflow.ellipsis,
  );
}