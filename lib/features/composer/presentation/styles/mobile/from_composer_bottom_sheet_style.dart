import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class FromComposerBottomSheetStyle {
  static const double space = 8.0;
  static const double searchIconSize = 14.0;
  static const double searchBarBottomSpace = 24.0;
  static const double scrollbarThickness = 8.0;
  static const double identityItemSize = 48.0;
  static const double identityItemBorderWidth = 0.5;
  static const double identityItemSpace = 12.0;

  static const EdgeInsetsGeometry closeButtonPadding = EdgeInsets.all(16.0);
  static const EdgeInsetsGeometry bodyPadding = EdgeInsets.symmetric(horizontal: 12.0);
  static const EdgeInsetsGeometry searchTextInputPadding = EdgeInsets.all(12.0);

  static final Color barrierColor = FixedColors.shadow.withValues(alpha: 0.4);
  static Color searchIconColor(BuildContext context) => context.colors.text.secondary;
  
  static const BorderRadius backgroundBorderRadius = BorderRadius.only(
    topLeft: Radius.circular(14),
    topRight: Radius.circular(14),
  );
  static const Radius radius = Radius.circular(10.0);
  static const BorderRadius borderRadius  = BorderRadius.all(radius);

  static BoxDecoration searchBarDecoration(BuildContext context) => BoxDecoration(
    borderRadius: const BorderRadius.all(Radius.circular(10)),
    color: context.colors.background.defaultColor
  );

  static TextStyle appBarTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontWeight: FontWeight.w700,
    fontSize: 20.0,
  );
  static TextStyle searchBarTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
  );
  static TextStyle searchHintTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.secondary,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
  );
  static TextStyle identityItemTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    color: context.colors.text.primary,
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
  );
  static TextStyle identityItemSubTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: context.colors.text.secondary
  );
}