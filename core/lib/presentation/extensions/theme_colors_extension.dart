import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/dialog/linagora_dialog_style.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

extension ThemeColorsExtension on BuildContext {
  /// The light or dark colour tokens of the current theme.
  TwakeUiColors get colors => TwakeUiColors.of(this);

  /// Status toasts keep their saturated light colours with white text in both themes, the dark ones are pastel.
  TwakeUiColors get toastColors => TwakeUiColors.light;

  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;

  /// Resting fill of chip buttons, an overlay so it shows on the page and on panels alike.
  Color get chipBackgroundColor => colors.action.selected;

  /// Fill of info banners: a light overlay in dark theme, [light] otherwise.
  Color bannerBackgroundColor(Color light) => isDarkTheme ? colors.action.hover : light;

  /// The design system dialog style with its fixed light colours swapped for the current theme tokens.
  LinagoraDialogStyle get dialogStyle {
    final material = LinagoraDialogStyle.material();
    final themeColors = colors;
    return material.copyWith(
      surfaceColor: themeColors.background.paper,
      dividerColor: themeColors.divider,
      titleTextStyle: material.titleTextStyle.copyWith(color: themeColors.text.primary),
      messageTextStyle: material.messageTextStyle.copyWith(color: themeColors.text.primary),
      iconColor: themeColors.text.icon,
    );
  }
}
