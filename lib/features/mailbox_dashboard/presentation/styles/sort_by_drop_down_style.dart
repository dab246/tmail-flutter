import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class SortByDropdownStyle {
  static const int dropdownElevation = 0;
  
  static const double height = 44;
  static const double dropdownMaxHeight = 332;
  static const double scrollbarThickness = 6;
  static const double checkedIconSize = 20;

  static const Offset dropdownOffset = Offset(0.0, -3.0);

  static BoxDecoration dropdownDecoration(BuildContext context) => BoxDecoration(
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    color: context.colors.background.paper,
    border: Border.all(color: context.colors.border.main),
    boxShadow: [BoxShadow(color: FixedColors.shadow.withValues(alpha: 0.12), blurRadius: 24)],
  );

  static const EdgeInsetsGeometry buttonPadding = EdgeInsetsDirectional.only(
    start: 12,
    end: 8,
  );
  static const EdgeInsetsGeometry dropdownPadding = EdgeInsets.all(12);
  static const MenuItemStyleData menuItemStyleData = MenuItemStyleData(
    height: height,
    padding: EdgeInsets.symmetric(horizontal: 12),
  );

  static const Radius dropdownScrollbarRadius = Radius.circular(40);

  static TextStyle menuItemStyle(BuildContext context) => ThemeUtils.textStyleInter400.copyWith(
    fontSize: 15,
    height: 20 / 15,
    letterSpacing: -0.15,
    color: context.colors.text.primary,
  );
}