import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:tmail_ui_user/features/mailbox_dashboard/presentation/delegates/dashboard_provider_listener_delegate.dart';
import 'package:tmail_ui_user/features/whats_new/domain/repository/release_notes_store.dart';
import 'package:tmail_ui_user/features/whats_new/presentation/providers/release_notes_providers.dart';
import 'package:tmail_ui_user/features/whats_new/presentation/widgets/whats_new_dialog.dart';
import 'package:tmail_ui_user/main/utils/app_config.dart';
import 'package:tmail_ui_user/main/utils/app_utils.dart';

/// Shows the release notes of the running build once per device, when the
/// signed-in user first reaches the mailbox.
class WhatsNewProviderListenerDelegate
    implements DashboardProviderListenerDelegate {
  bool _isDisposed = false;

  @override
  void setup(WidgetRef ref, BuildContext Function() contextOf) {
    final store = ref.read(releaseNotesStoreProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) unawaited(_showUnseenNotes(store, contextOf));
    });
  }

  @override
  void dispose() => _isDisposed = true;

  Future<void> _showUnseenNotes(
    ReleaseNotesStore store,
    BuildContext Function() contextOf,
  ) async {
    final notes = await store.readUnseen(
      Localizations.localeOf(contextOf()).languageCode,
    );
    if (notes == null || _isDisposed) return;
    final banner = await store.readBanner();
    if (_isDisposed) return;
    await showDialog<void>(
      context: contextOf(),
      barrierColor: LinagoraDialogStyle.barrierColor,
      builder: (dialogContext) => PointerInterceptor(
        child: WhatsNewDialog(
          notes: notes,
          banner: banner,
          releaseNotesUrl: AppConfig.releaseNotesUrl,
          onDismiss: () => Navigator.of(dialogContext).pop(),
          onOpenReleaseNotesLink: AppUtils.launchLink,
        ),
      ),
    );
    await store.markSeen();
  }
}
