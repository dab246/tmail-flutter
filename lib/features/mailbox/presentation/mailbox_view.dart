import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/base/widget/scrollbar_list_view.dart';
import 'package:tmail_ui_user/features/mailbox/presentation/base_mailbox_view.dart';
import 'package:tmail_ui_user/features/mailbox/presentation/widgets/sidebar/mailbox_sidebar_footer.dart';

class MailboxView extends BaseMailboxView {

  MailboxView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.colors.background.paper,
      shape: InputBorder.none,
      shadowColor: FixedColors.shadow.withValues(alpha: 0.2),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PopScope(
              canPop: false,
              onPopInvokedWithResult: (_, __) {
                if (!PlatformInfo.isAndroid) return;
                controller.mailboxDashBoardController.closeMailboxMenuDrawer();
              },
              child: buildMailboxAppBar(),
            ),
            Expanded(
              child: RefreshIndicator(
                color: context.colors.primary.main,
                onRefresh: controller.refreshAllMailbox,
                notificationPredicate:
                    ScrollbarListView.isVerticalScrollNotification,
                child: buildSidebarMenu(
                  context,
                  footerItems: const [MailboxSidebarFooter()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
