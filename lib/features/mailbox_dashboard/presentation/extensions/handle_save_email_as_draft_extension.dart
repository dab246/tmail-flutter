
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:tmail_ui_user/features/mailbox_dashboard/presentation/controller/mailbox_dashboard_controller.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';
import 'package:tmail_ui_user/main/routes/route_navigation.dart';

extension HandleSaveEmailAsDraftExtension on MailboxDashBoardController {

  void handleUpdateEmailAsDraftsSuccess() {
    if (currentContext == null || currentOverlayContext == null) return;

    appToast.showToastMessage(
      currentOverlayContext!,
      AppLocalizations.of(currentContext!).drafts_saved,
      leadingSVGIcon: imagePaths.icMailboxDraftsAction,
      leadingSVGIconColor: currentOverlayContext!.toastColors.success.contrastText,
      backgroundColor: currentOverlayContext!.toastColors.success.main,
      textColor: currentOverlayContext!.toastColors.success.contrastText,
    );
  }
}
