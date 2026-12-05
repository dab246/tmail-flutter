
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:tmail_ui_user/features/download/domain/state/download_attachment_for_web_state.dart';

class DownloadAttachmentLoadingBar extends StatelessWidget {

  final dynamic viewState;

  const DownloadAttachmentLoadingBar({super.key, this.viewState});

  @override
  Widget build(BuildContext context) {
    if (viewState is StartDownloadAttachmentForWeb) {
      return LinearProgressIndicator(
        color: context.colors.primary.main,
        minHeight: 5,
        backgroundColor: context.colors.action.selected);
    } if (viewState is DownloadingAttachmentForWeb) {
      return LinearPercentIndicator(
        padding: EdgeInsets.zero,
        lineHeight: 5,
        percent: viewState.progress / 100,
        barRadius: const Radius.circular(1),
        backgroundColor: context.colors.action.selected,
        progressColor: context.colors.primary.main);
    } else {
      return const SizedBox.shrink();
    }
  }
}
