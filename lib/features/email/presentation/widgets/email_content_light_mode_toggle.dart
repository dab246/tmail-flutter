import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/button/tmail_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

typedef EmailContentBuilder = Widget Function(
  BuildContext context,
  bool forceLightContent,
);

/// Lets the reader show one email body in light mode while the app is dark.
/// Key it by email id so every email opens in the app theme again.
/// Hidden until [content] loads.
class EmailContentLightModeToggle extends StatefulWidget {
  final String? content;
  final EmailContentBuilder builder;

  const EmailContentLightModeToggle({
    super.key,
    required this.content,
    required this.builder,
  });

  @override
  State<EmailContentLightModeToggle> createState() =>
      _EmailContentLightModeToggleState();
}

class _EmailContentLightModeToggleState
    extends State<EmailContentLightModeToggle> {
  bool _forceLightContent = false;

  void _toggle() => setState(() => _forceLightContent = !_forceLightContent);

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).brightness != Brightness.dark ||
        widget.content == null) {
      return widget.builder(context, false);
    }
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TMailButtonWidget.fromText(
            key: const Key('email_content_light_mode_toggle'),
            text: _forceLightContent ? l10n.viewInDarkMode : l10n.viewInLightMode,
            backgroundColor: Colors.transparent,
            textStyle: ThemeUtils.textStyleInter500().copyWith(
              color: context.colors.primary.main,
              fontSize: 13,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            onTapActionCallback: _toggle,
          ),
        ),
        widget.builder(context, _forceLightContent),
      ],
    );
  }
}
