import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

class AttachmentListStyles {
  static const double headerBorderWidth = 1.0;
  static const double titleSpace = 8.0;
  static const double scrollbarThickness = 8.0;
  static const double buttonsSpaceBetween = 12.0;
  static const double dialogBottomSpace = 20.0;
  static const double buttonBorderWidth = 1.0;

  static const RoundedRectangleBorder shapeBorder = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16.0))
  );
  static const EdgeInsets dialogPaddingWeb = EdgeInsets.symmetric(
    horizontal: 336.0,
    vertical: 112.0
  );
  static const EdgeInsets dialogPaddingTablet = EdgeInsets.symmetric(
    horizontal: 64.0,
    vertical: 160.0
  );
  static const EdgeInsetsGeometry headerPadding = EdgeInsets.only(
    top: 8,
    bottom: 8,
    right: 4
  );
  static const EdgeInsetsGeometry listAreaPadding = EdgeInsets.all(12.0);
  static const EdgeInsetsGeometry listAreaPaddingMobile = EdgeInsets.symmetric(vertical: 12);
  static const EdgeInsetsGeometry buttonsPadding = EdgeInsets.symmetric(
    horizontal: 24.0,
    vertical: 12.0
  );
  static const EdgeInsetsGeometry closeButtonPadding = EdgeInsets.all(12.0);
  static const EdgeInsetsGeometry actionButtonsRowPadding = EdgeInsets.only(top: 12);

  static Color bodyBackgroundColor(BuildContext context) => context.colors.background.paper;
  static Color headerBorderColor(BuildContext context) => context.colors.divider;
  static Color titleTextColor(BuildContext context) => context.colors.text.primary;
  static Color subTitleTextColor(BuildContext context) => context.colors.text.secondary;
  static Color scrollbarTrackColor(BuildContext context) => context.colors.background.defaultColor;
  static Color scrollbarThumbColor(BuildContext context) => context.colors.action.disabled;
  static const Color scrollbarTrackBorderColor = Colors.transparent;
  static Color separatorColor(BuildContext context) => context.colors.border.main;
  static const Color downloadAllButtonColor = Colors.transparent;
  static const Color cancelButtonColor = Colors.transparent;
  static Color downloadAllButtonTextColor(BuildContext context) => context.colors.primary.main;
  static Color cancelButtonTextColor(BuildContext context) => context.colors.primary.main;
  static Color cancelButtonBorderColor(BuildContext context) => context.colors.border.main;
  static final Color barrierColor = FixedColors.shadow.withValues(alpha: 0.4);
  static const Color modalBackgroundColor = Colors.transparent;
  static const Color buttonBorderDefaultColor = Colors.transparent;

  static const BorderRadiusGeometry bodyBorderRadius = BorderRadius.all(Radius.circular(16.0));
  
  static const Radius scrollbarTrackRadius = Radius.circular(10.0);
  static const Radius scrollbarThumbRadius = Radius.circular(10.0);
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(10.0));
  static const BorderRadiusGeometry modalRadius = BorderRadius.only(
    topRight: Radius.circular(14),
    topLeft: Radius.circular(14),
  );

  static BoxDecoration dialogBodyDecoration(BuildContext context) => BoxDecoration(
    color: bodyBackgroundColor(context),
    borderRadius: bodyBorderRadius
  );
  static BoxDecoration dialogBodyDecorationMobile(BuildContext context) => BoxDecoration(
    border: Border(
      top: BorderSide(
        color: headerBorderColor(context),
        width: headerBorderWidth,
      )
    )
  );
  static BoxDecoration headerDecoration(BuildContext context) => BoxDecoration(
    border: Border(
      bottom: BorderSide(
        color: headerBorderColor(context),
        width: headerBorderWidth
      )
    )
  );

  static const double titleFontSize = 17.0;
  static const double subTitleFontSize = 12.0;

  static const FontWeight titleFontWeight = FontWeight.w700;
  static const FontWeight subTitleFontWeight = FontWeight.w400;
  static const FontWeight buttonFontWeight = FontWeight.w500;

  static TextStyle titleTextStyle(BuildContext context) =>
      ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: titleFontSize,
    fontWeight: titleFontWeight,
    color: titleTextColor(context),
  );
  static TextStyle subTitleTextStyle(BuildContext context) =>
      ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: subTitleFontSize,
    fontWeight: subTitleFontWeight,
    color: subTitleTextColor(context),
  );
  static TextStyle downloadAllButtonTextStyle(BuildContext context) =>
      ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: titleFontSize,
    fontWeight: buttonFontWeight,
    color: downloadAllButtonTextColor(context),
  );
  static TextStyle cancelButtonTextStyle(BuildContext context) =>
      ThemeUtils.defaultTextStyleInterFont.copyWith(
    fontSize: titleFontSize,
    fontWeight: buttonFontWeight,
    color: cancelButtonTextColor(context),
  );
}