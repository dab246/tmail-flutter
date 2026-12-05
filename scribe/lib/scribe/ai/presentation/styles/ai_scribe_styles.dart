import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';

abstract final class AIScribeColors {
  // Backgrounds
  static Color background(BuildContext context) => context.colors.background.paper;
  static Color mainActionButtonBackground(BuildContext context) =>
      context.colors.primary.main.withValues(alpha: 0.16);
  static Color sendPromptBackground(BuildContext context) => context.colors.primary.main;
  static Color sendPromptBackgroundDisabled(BuildContext context) =>
      context.colors.primary.main.withValues(alpha: 0.16);

  // Icons
  static Color scribeIcon(BuildContext context) => context.colors.primary.main;
  static Color aiAssistantIcon(BuildContext context) => context.colors.primary.main;
  static Color secondaryIcon(BuildContext context) => context.colors.text.icon;

  // Overlays
  static final Color dialogBarrier = FixedColors.shadow.withValues(alpha: 0.12);

  // Gradients
  static const LinearGradient barGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: FixedColors.aiScribeGradient,
    stops: [0.0, 0.75, 1.0],
  );
}

abstract final class AIScribeShadows {
  static final List<BoxShadow> sparkleIcon = [
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.08),
      blurRadius: 3,
      offset: const Offset(0, 1.5),
    ),
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 3),
    ),
  ];

  static final List<BoxShadow> modal = [
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.12),
      spreadRadius: 0.5,
    ),
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.11),
      spreadRadius: 2,
      blurRadius: 26,
      offset: const Offset(0, 6),
    ),
  ];

  static final List<BoxShadow> contentCard = [
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.1),
      spreadRadius: 0,
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: FixedColors.shadow.withValues(alpha: 0.1),
      spreadRadius: 0,
      blurRadius: 2,
      offset: const Offset(0, 2),
    ),
  ];
}

abstract final class AIScribeTextStyles {
  static TextStyle menuItem(BuildContext context) =>
      ThemeUtils.textStyleInter400.copyWith(
    fontSize: 14,
    height: 21.01 / 14,
    letterSpacing: -0.15,
    color: context.colors.text.primary,
  );

  static TextStyle searchBarHint(BuildContext context) =>
      ThemeUtils.textStyleInter500().copyWith(
    fontSize: 14,
    height: 22 / 14,
    letterSpacing: 0.4,
    color: context.colors.text.secondary,
  );

  static TextStyle searchBar(BuildContext context) =>
      ThemeUtils.textStyleInter400.copyWith(
    fontSize: 14,
    height: 24 / 14,
    letterSpacing: 0.4,
    color: context.colors.text.primary,
  );

  static TextStyle suggestionTitle(BuildContext context) =>
      ThemeUtils.textStyleInter700().copyWith(
    fontSize: 14,
    height: 22 / 14,
    letterSpacing: 0.4,
    color: context.colors.text.primary,
  );

  static TextStyle suggestionLoading(BuildContext context) =>
      ThemeUtils.textStyleInter400.copyWith(
    fontSize: 14,
    height: 22 / 14,
    letterSpacing: 0.4,
    color: context.colors.text.primary,
  );

  static TextStyle suggestionContent(BuildContext context) =>
      ThemeUtils.textStyleInter400.copyWith(
    fontSize: 14,
    height: 22 / 14,
    letterSpacing: 0.4,
    color: context.colors.text.primary,
  );

  static TextStyle contentCard(BuildContext context) => suggestionContent(context);

  static TextStyle mainActionButton(BuildContext context) =>
      ThemeUtils.textStyleInter500().copyWith(
    color: context.colors.primary.main,
  );
}

abstract final class AIScribeSizes {
  // Border radius
  static const double menuRadius = 6;
  static const double menuItemRadius = 6;
  static const double searchBarRadius = 10;
  static const double scribeButtonRadius = 100;
  static const double aiAssistantIconRadius = 8;
  static const double contentCardRadius = 16;
  static const double improveButtonBorderRadius = 4;
  static const double bottomBarRadius = 28;

  // Width / height
  static const double menuItemHeight = 40;
  static const double searchBarMinHeight = 48;
  static const double searchBarMaxHeight = 100;
  static const double searchBarWidth = 405;

  static const double submenuWidth = 191;
  static const double submenuMaxHeight = 352;
  static const double contextMenuWidth = 191;
  static const double contextMenuHeight = 352;

  static const double modalMaxHeight = 256;
  static const double modalMaxWidth = 405;
  static const double suggestionModalMaxWidth = 482;
  static const double suggestionModalMinHeight = 96;
  static const double suggestionModalMaxHeight = 587;
  static const double contentCardMaxHeight = 240;

  static const double infoHeight = 120;

  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double mobileFactor = 0.9;

  // Spacing
  static const double screenEdgePadding = 16;
  static const double fieldSpacing = 8;
  static const double submenuSpacing = 6;
  static const double modalSpacing = 26;
  static const double modalWithoutContentSpacing = 12;
  static const double keyboardSpacing = 12;
  static const double successSpacing = 12;

  // Elevation
  static const double dialogElevation = 8;

  // Icon sizes
  static const double icon = 18;
  static const double sendIcon = 16;
  static const double scribeIcon = 12;
  static const double scribeMobileIcon = 16;
  static const double aiAssistantIcon = 24;
  static const double bottomSheetIcon = 20;

  // Button sizes
  static const double minButtonWidth = 72;
  static const double minButtonMobileWidth = 90;
  static const double buttonHeight = 36;
  static const double buttonMobileHeight = 48;

  // Padding
  static const EdgeInsetsGeometry menuItemPadding =
      EdgeInsetsDirectional.only(start: 16, end: 10);

  static const EdgeInsetsGeometry menuCategoryItemPadding =
      EdgeInsetsDirectional.symmetric(horizontal: 14);

  static const EdgeInsetsGeometry searchBarPadding =
      EdgeInsetsDirectional.symmetric(horizontal: 16);

  static const EdgeInsetsGeometry searchBarMobilePadding =
      EdgeInsetsDirectional.all(16);

  static const EdgeInsetsGeometry suggestionContentPadding =
      EdgeInsetsDirectional.all(16);

  static const EdgeInsetsGeometry suggestionInfoPadding =
      EdgeInsetsDirectional.only(bottom: 16);

  static const EdgeInsetsGeometry suggestionHeaderPadding =
      EdgeInsetsDirectional.only(start: 16, top: 8, end: 8, bottom: 8);

  static const EdgeInsetsGeometry suggestionFooterPadding =
      EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 16);

  static const EdgeInsetsGeometry scribeButtonPadding =
      EdgeInsetsDirectional.all(6);

  static const EdgeInsetsGeometry mainActionButtonPadding =
      EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 8);

  static const EdgeInsetsGeometry contextMenuPadding =
      EdgeInsetsDirectional.symmetric(vertical: 8);

  static const EdgeInsetsGeometry aiAssistantIconPadding =
      EdgeInsetsDirectional.all(5);

  static const EdgeInsetsGeometry sendIconPadding =
      EdgeInsetsDirectional.all(8);

  static const EdgeInsetsGeometry backIconPadding =
      EdgeInsetsDirectional.only(end: 8.0, top: 8.0, bottom: 8.0);

  static const EdgeInsetsGeometry contentCardMargin =
      EdgeInsetsDirectional.only(start: 16, top: 0, end: 16, bottom: 8);

  static const EdgeInsetsGeometry contentCardPadding =
      EdgeInsetsDirectional.all(16);

  static const EdgeInsetsGeometry improveButtonPadding =
      EdgeInsetsDirectional.only(start: 14, top: 6, end: 10, bottom: 6);
}
