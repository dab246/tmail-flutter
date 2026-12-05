import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class FromComposerDropDownWidgetStyle {
  FromComposerDropDownWidgetStyle._();

  static const double space = 8.0;
  static const double dropdownItemSpace = 12.0;
  static const double avatarSize = 48.0;
  static const double avatarBorderWidth = 0.5;
  static const double dropdownTopBarHeight = 32.0;
  static const double buttonHeight = 32.0;
  static const double buttonWidth = 411.0;

  static const EdgeInsetsGeometry prefixPadding = EdgeInsetsDirectional.only(top: 16.0);
  static const EdgeInsetsGeometry editIdentityIconPadding = EdgeInsets.all(5.0);
  static const EdgeInsetsGeometry dropdownButtonPadding = EdgeInsets.symmetric(vertical: 8.0);
  static const EdgeInsetsGeometry dropdownItemPadding = EdgeInsets.symmetric(vertical: 12.0);
  static const EdgeInsetsGeometry dropdownTopBarPadding = EdgeInsets.only(
    top: 12.0,
    left: 20.0,
    right: 20.0,
  );
  static const EdgeInsetsGeometry buttonPadding = EdgeInsets.only(
    top: 4.0,
    bottom: 4.0,
    right: 4.0,
    left: 8.0,
  );

  static const editIdentityIconBorderRadius = BorderRadius.all(Radius.circular(12.0));

  static BoxDecoration buttonDecoration(BuildContext context) => BoxDecoration(
    borderRadius: const BorderRadius.all(Radius.circular(10.0)),
    color: context.colors.background.defaultColor,
  );

  static ButtonStyleData buttonStyleData(BuildContext context) => ButtonStyleData(
    width: buttonWidth,
    height: buttonHeight,
    padding: buttonPadding,
    decoration: buttonDecoration(context),
  );
  static DropdownStyleData dropdownStyleData(BuildContext context) => DropdownStyleData(
    maxHeight: 272.0,
    decoration: BoxDecoration(
      borderRadius: const BorderRadius.all(Radius.circular(10.0)),
      color: context.colors.background.paper,
    ),
    width: 381.0,
    elevation: 4,
    offset: const Offset(0.0, -8.0),
    scrollbarTheme: ScrollbarThemeData(
      radius: const Radius.circular(40.0),
      thickness: WidgetStateProperty.all<double>(6.0),
      thumbVisibility: WidgetStateProperty.all<bool>(true),
    )
  );
  static MenuItemStyleData menuIemStyleData(BuildContext context) => MenuItemStyleData(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    height: 72,
    overlayColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) => context.colors.background.paper)
  );
  static TextStyle avatarTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: context.colors.text.primary,
  );
  static TextStyle dropdownItemTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.text.primary,
  );
  static TextStyle dropdownItemSubTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: context.colors.text.secondary
  );
  static TextStyle dropdownTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: context.colors.text.primary,
  );
  static TextStyle dropdownButtonTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.text.primary
  );
  static TextStyle dropdownButtonSubTitleTextStyle(BuildContext context) => ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: context.colors.text.secondary
  );
  static TextStyle prefixLabelTextStyle(BuildContext context) => ThemeUtils.textStyleBodyBody1(
    color: context.colors.text.secondary,
  );
}