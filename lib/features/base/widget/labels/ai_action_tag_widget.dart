import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/base/widget/labels/tag_widget.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

class AiActionTagWidget extends StatelessWidget {
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Widget? actionWidget;

  const AiActionTagWidget({
    super.key,
    this.margin,
    this.padding,
    this.actionWidget,
  });

  @override
  Widget build(BuildContext context) {
    return TagWidget(
      text: AppLocalizations.of(context).actionRequired,
      backgroundColor: FixedColors.aiActionTag,
      textColor: FixedColors.onColored,
      isTruncateText: true,
      showTooltip: PlatformInfo.isWeb,
      actionWidget: actionWidget,
      margin: margin,
      padding: padding,
    );
  }
}
