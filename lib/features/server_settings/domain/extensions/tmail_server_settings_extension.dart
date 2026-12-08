import 'package:flutter/material.dart';
import 'package:jmap_dart_client/jmap/account_id.dart';
import 'package:jmap_dart_client/jmap/core/session/session.dart';
import 'package:server_settings/server_settings/tmail_server_settings.dart';
import 'package:tmail_ui_user/features/home/domain/extensions/session_extensions.dart';

extension TmailServerSettingsExtension on TMailServerSettings {
  /// Drops the settings the server keeps read-only, so the update is not rejected.
  TMailServerSettings normalized(Session session, AccountId accountId) {
    final isLanguageReadOnly = session.isLanguageReadOnly(accountId);
    final isThemeReadOnly = session.isThemeReadOnly(accountId);
    if (!isLanguageReadOnly && !isThemeReadOnly) return this;

    return TMailServerSettings(
      id: id,
      settings: TMailServerSettingOptions(
        alwaysReadReceipts: settings?.alwaysReadReceipts,
        displaySenderPriority: settings?.displaySenderPriority,
        language: isLanguageReadOnly ? null : settings?.language,
        aiLabelCategorizationEnabled: settings?.aiLabelCategorizationEnabled,
        sentryUserOptIn: settings?.sentryUserOptIn,
        appearanceTheme: isThemeReadOnly ? null : settings?.appearanceTheme,
      ),
    );
  }
}

extension TMailServerSettingOptionsTheme on TMailServerSettingOptions {
  /// The theme Twake Workplace set, or null when it sets none this app knows.
  ThemeMode? get workplaceThemeMode => switch (appearanceTheme) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    'auto' => ThemeMode.system,
    _ => null,
  };

  /// The theme the app must follow, only when Twake Workplace owns the setting.
  ThemeMode? themeModeOwnedByWorkplace(
    Session session,
    AccountId accountId, {
    required bool isInsideCozy,
  }) =>
      session.isThemeManagedByWorkplace(accountId, isInsideCozy: isInsideCozy)
          ? workplaceThemeMode
          : null;
}
