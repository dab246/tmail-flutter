import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/views/dialog/confirm_dialog_button.dart';
import 'package:core/presentation/views/loading/cupertino_loading_widget.dart';
import 'package:flutter/material.dart';

class ModalListActionButtonWidget extends StatelessWidget {
  final String positiveLabel;
  final String negativeLabel;
  final Key? positiveKey;
  final Key? negativeKey;
  final VoidCallback onNegativeAction;
  final VoidCallback onPositiveAction;
  final EdgeInsetsGeometry? padding;
  final bool isPositiveActionEnabled;
  final bool isProgressing;
  final Color? positiveColor;

  const ModalListActionButtonWidget({
    super.key,
    required this.positiveLabel,
    required this.negativeLabel,
    required this.onPositiveAction,
    required this.onNegativeAction,
    this.isPositiveActionEnabled = true,
    this.isProgressing = false,
    this.positiveColor,
    this.padding,
    this.positiveKey,
    this.negativeKey,
  });

  @override
  Widget build(BuildContext context) {
    Widget negativeButton = Container(
      constraints: const BoxConstraints(minWidth: 67),
      height: 48,
      child: ConfirmDialogButton(
        key: negativeKey,
        label: negativeLabel,
        onTapAction: onNegativeAction,
      ),
    );

    Widget positiveButton = Container(
      constraints: const BoxConstraints(minWidth: 153),
      height: 48,
      child: ConfirmDialogButton(
        key: positiveKey,
        label: positiveLabel,
        backgroundColor: isPositiveActionEnabled
            ? positiveColor ?? context.colors.primary.main
            : context.colors.divider.withValues(alpha: 0.12),
        textColor: isPositiveActionEnabled
            ? context.colors.primary.contrastText
            : context.colors.text.disabled,
        onTapAction: isPositiveActionEnabled ? onPositiveAction : null,
      ),
    );

    Widget progressingButton = SizedBox(
      height: 48,
      width: 153,
      child: ConfirmDialogButton(
        label: positiveLabel,
        padding: EdgeInsets.zero,
        backgroundColor: positiveColor ?? context.colors.primary.main,
        child: CupertinoLoadingWidget(
          color: context.colors.primary.contrastText,
          semanticLabel: positiveLabel,
        ),
      ),
    );

    Widget bodyWidget = Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Flexible(child: negativeButton),
        const SizedBox(width: 8),
        Flexible(
          child: isProgressing ? progressingButton : positiveButton,
        ),
      ],
    );

    if (padding != null) {
      return Padding(padding: padding!, child: bodyWidget);
    } else {
      return bodyWidget;
    }
  }
}
