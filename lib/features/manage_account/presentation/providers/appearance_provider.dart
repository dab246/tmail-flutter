import 'package:core/utils/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tmail_ui_user/features/manage_account/domain/model/preferences/appearance_config.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/local/local_cache_managers_providers.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/manage_account_data_providers.dart';

part 'appearance_provider.g.dart';

@Riverpod(keepAlive: true)
class Appearance extends _$Appearance {
  int _latestSelection = 0;

  @override
  ThemeMode build() {
    ref.watch(preferencesSettingManagerProvider);
    return _storedThemeMode();
  }

  /// Applies [themeMode] at once and stores it on the device, rolling back
  /// to the stored mode when it cannot be stored.
  Future<void> select(ThemeMode themeMode) async {
    if (state == themeMode) return;
    state = themeMode;
    final selection = ++_latestSelection;
    final result = await ref
        .read(updateLocalSettingsInteractorProvider)
        .execute(AppearanceConfig(themeMode: themeMode))
        .last;
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure == null || !ref.mounted) return;
    logWarning('Appearance::select(): $failure');
    // A newer pick owns the state, even when it chose the same mode. The stored mode survives earlier failed picks too.
    if (selection == _latestSelection) state = _storedThemeMode();
  }

  ThemeMode _storedThemeMode() =>
      ref.read(preferencesSettingManagerProvider).getAppearanceConfig().themeMode;
}
