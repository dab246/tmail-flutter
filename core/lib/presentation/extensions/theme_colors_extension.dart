import 'package:flutter/widgets.dart';
import 'package:linagora_design_flutter/dialog/linagora_dialog_style.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

extension ThemeColorsExtension on BuildContext {
  /// The light or dark colour tokens of the current theme.
  TwakeUiColors get colors => TwakeUiColors.of(this);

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
