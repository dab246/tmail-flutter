import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tmail_ui_user/features/mailbox_dashboard/presentation/controller/mailbox_dashboard_controller.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/appearance_provider.dart';
import 'package:tmail_ui_user/features/server_settings/domain/extensions/tmail_server_settings_extension.dart';
import 'package:tmail_ui_user/features/server_settings/domain/state/get_server_setting_state.dart';
import 'package:tmail_ui_user/main/providers/cozy/inside_cozy_provider.dart';
import 'package:tmail_ui_user/main/routes/route_navigation.dart';

extension InitializeAppTheme on MailboxDashBoardController {
  /// Follows the theme of Twake Workplace when it embeds the app and owns the setting, stored so the next start opens in it.
  Future<void> initializeAppTheme(GetServerSettingSuccess success) async {
    final session = sessionCurrent;
    final accountId = this.accountId.value;
    if (session == null || accountId == null) return;
    final context = currentContext;
    if (context == null) return;

    final container = ProviderScope.containerOf(context, listen: false);
    final isInsideCozy = await container.read(insideCozyProvider.future);
    final themeMode = success.settingOption.themeModeOwnedByWorkplace(
      session,
      accountId,
      isInsideCozy: isInsideCozy,
    );
    if (themeMode == null) return;
    await container.read(appearanceProvider.notifier).select(themeMode);
  }
}
