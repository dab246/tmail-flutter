import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/account/account.dart';
import 'package:jmap_dart_client/jmap/account_id.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/core/capability/capability_identifier.dart';
import 'package:jmap_dart_client/jmap/core/capability/capability_properties.dart';
import 'package:jmap_dart_client/jmap/core/session/session.dart';
import 'package:jmap_dart_client/jmap/core/state.dart';
import 'package:jmap_dart_client/jmap/core/user_name.dart';
import 'package:server_settings/server_settings/capability_server_settings.dart';
import 'package:server_settings/server_settings/tmail_server_settings.dart';
import 'package:tmail_ui_user/features/home/domain/extensions/session_extensions.dart';
import 'package:tmail_ui_user/features/server_settings/domain/extensions/tmail_server_settings_extension.dart';

import '../../../../fixtures/account_fixtures.dart';

Session _session({bool isLanguageReadOnly = false, bool isThemeReadOnly = false}) => Session(
      const {},
      {
        AccountFixtures.aliceAccountId: Account(
          AccountName('alice@domain.tld'),
          true,
          false,
          <CapabilityIdentifier, CapabilityProperties>{
            capabilityServerSettings: SettingsCapability(
              readOnlyProperties: [
                if (isLanguageReadOnly) 'language',
                if (isThemeReadOnly) 'appearance.theme',
              ],
            ),
          },
        ),
      },
      {},
      UserName('alice@domain.tld'),
      Uri.parse('/jmap'),
      Uri.parse('/download'),
      Uri.parse('/upload'),
      Uri.parse('/eventSource'),
      State('state'),
    );

TMailServerSettings _normalize(
  TMailServerSettings settings, {
  bool isLanguageReadOnly = false,
  bool isThemeReadOnly = false,
}) => settings.normalized(
      _session(isLanguageReadOnly: isLanguageReadOnly, isThemeReadOnly: isThemeReadOnly),
      AccountFixtures.aliceAccountId,
    );

void main() {
  group('TmailServerSettingsExtension.normalized', () {
    test('returns the settings untouched when language is writable', () {
      final settings = TMailServerSettings(
        settings: TMailServerSettingOptions(language: 'fr'),
      );

      final normalized = _normalize(settings, isLanguageReadOnly: false);

      expect(normalized.settings?.language, 'fr');
    });

    test('drops language when the server marks it read-only', () {
      final settings = TMailServerSettings(
        settings: TMailServerSettingOptions(language: 'fr'),
      );

      final normalized = _normalize(settings, isLanguageReadOnly: true);

      expect(normalized.settings?.language, isNull);
    });

    test('keeps every other known setting when dropping language', () {
      final settings = TMailServerSettings(
        settings: TMailServerSettingOptions(
          language: 'fr',
          alwaysReadReceipts: true,
          displaySenderPriority: false,
          aiLabelCategorizationEnabled: true,
          sentryUserOptIn: true,
        ),
      );

      final normalized = _normalize(settings, isLanguageReadOnly: true);

      expect(normalized.settings?.alwaysReadReceipts, isTrue);
      expect(normalized.settings?.displaySenderPriority, isFalse);
      expect(normalized.settings?.aiLabelCategorizationEnabled, isTrue);
      expect(normalized.settings?.sentryUserOptIn, isTrue,
          reason: 'a read-only language must not erase the Sentry opt-in');
    });

    test('preserves the settings id so the update targets the same singleton', () {
      final settings = TMailServerSettings(
        settings: TMailServerSettingOptions(language: 'fr'),
      );

      final normalized = _normalize(settings, isLanguageReadOnly: true);

      expect(normalized.id, settings.id);
    });

    test('tolerates a settings payload that is absent', () {
      final normalized = _normalize(TMailServerSettings(), isLanguageReadOnly: true);

      expect(normalized.settings?.toJson(), isEmpty);
    });
  });
  group('TmailServerSettingsExtension.normalized with the Workplace theme', () {
    final settings = TMailServerSettings(
      settings: TMailServerSettingOptions(
        language: 'fr',
        appearanceTheme: 'dark',
        sentryUserOptIn: true,
      ),
    );

    test('keeps the theme when the server lets the app write it', () {
      final normalized = _normalize(settings, isLanguageReadOnly: true);

      expect(normalized.settings?.appearanceTheme, 'dark');
      expect(normalized.settings?.language, isNull);
    });

    test('drops the theme and keeps the rest when the server marks it read-only', () {
      final normalized = _normalize(settings, isThemeReadOnly: true);

      expect(normalized.settings?.appearanceTheme, isNull);
      expect(normalized.settings?.language, 'fr');
      expect(normalized.settings?.sentryUserOptIn, isTrue);
    });

    test('drops both when both are read-only', () {
      final normalized = _normalize(settings, isLanguageReadOnly: true, isThemeReadOnly: true);

      expect(normalized.settings?.toJson().keys, ['sentry.user-opt-in']);
    });

    test('keeps everything when nothing is read-only', () {
      final normalized = _normalize(settings);

      expect(normalized, same(settings));
    });
  });

  group('SessionExtensions.isThemeReadOnly', () {
    test('is true only when the server lists the theme as read-only', () {
      expect(_session(isThemeReadOnly: true).isThemeReadOnly(AccountFixtures.aliceAccountId), isTrue);
      expect(_session(isLanguageReadOnly: true).isThemeReadOnly(AccountFixtures.aliceAccountId), isFalse);
      expect(_session().isThemeReadOnly(AccountFixtures.aliceAccountId), isFalse);
    });

    test('is false for an account without the settings capability', () {
      expect(_session(isThemeReadOnly: true).isThemeReadOnly(AccountId(Id('other-account'))), isFalse);
    });
  });

  group('TMailServerSettingOptions theme', () {
    test('reads and writes the theme under the server key', () {
      final options = TMailServerSettingOptions.fromJson({'appearance.theme': 'dark'});

      expect(options.appearanceTheme, 'dark');
      expect(options.toJson(), {'appearance.theme': 'dark'});
      expect(TMailServerSettingOptions().toJson().containsKey('appearance.theme'), isFalse);
    });

    test('keeps the theme through copyWith and withSentryUserOptIn', () {
      final options = TMailServerSettingOptions(appearanceTheme: 'light');

      expect(options.copyWith(language: 'fr').appearanceTheme, 'light');
      expect(options.withSentryUserOptIn(true).appearanceTheme, 'light');
    });

    test('maps the Workplace values to theme modes', () {
      expect(TMailServerSettingOptions(appearanceTheme: 'light').workplaceThemeMode, ThemeMode.light);
      expect(TMailServerSettingOptions(appearanceTheme: 'dark').workplaceThemeMode, ThemeMode.dark);
      expect(TMailServerSettingOptions(appearanceTheme: 'auto').workplaceThemeMode, ThemeMode.system);
    });

    test('SHOULD NOT give a theme for an absent or unknown value', () {
      for (final value in [null, '', 'DARK', 'system', 'blue']) {
        expect(TMailServerSettingOptions(appearanceTheme: value).workplaceThemeMode, isNull, reason: '$value');
      }
    });
  });
  group('TMailServerSettingOptions.themeModeOwnedByWorkplace', () {
    final dark = TMailServerSettingOptions(appearanceTheme: 'dark');
    final aliceId = AccountFixtures.aliceAccountId;

    test('gives the Workplace theme inside Cozy when the server marks it read-only', () {
      expect(
        dark.themeModeOwnedByWorkplace(_session(isThemeReadOnly: true), aliceId, isInsideCozy: true),
        ThemeMode.dark,
      );
    });

    test('SHOULD NOT override the device choice outside Cozy, standalone web or mobile', () {
      expect(
        dark.themeModeOwnedByWorkplace(_session(isThemeReadOnly: true), aliceId, isInsideCozy: false),
        isNull,
      );
    });

    test('SHOULD NOT override the device choice inside Cozy when the app may change the theme', () {
      expect(
        dark.themeModeOwnedByWorkplace(_session(isLanguageReadOnly: true), aliceId, isInsideCozy: true),
        isNull,
      );
    });

    test('SHOULD NOT give a theme inside Cozy when the server sets no known value', () {
      expect(
        TMailServerSettingOptions().themeModeOwnedByWorkplace(_session(isThemeReadOnly: true), aliceId, isInsideCozy: true),
        isNull,
      );
    });

    test('still drops the read-only theme from the update outside Cozy, the server rejects it anyway', () {
      final normalized = _normalize(
        TMailServerSettings(settings: TMailServerSettingOptions(appearanceTheme: 'dark')),
        isThemeReadOnly: true,
      );

      expect(normalized.settings?.appearanceTheme, isNull);
    });
  });
}
