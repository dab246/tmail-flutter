import 'dart:async';
import 'dart:convert';

import 'package:core/presentation/state/failure.dart';
import 'package:core/presentation/state/success.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tmail_ui_user/features/manage_account/data/local/preferences_setting_manager.dart';
import 'package:tmail_ui_user/features/manage_account/domain/model/preferences/appearance_config.dart';
import 'package:tmail_ui_user/features/manage_account/domain/model/preferences/preferences_config.dart';
import 'package:tmail_ui_user/features/manage_account/domain/state/update_local_settings_state.dart';
import 'package:tmail_ui_user/features/manage_account/domain/usecases/update_local_settings_interactor.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/appearance_provider.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/local/local_cache_managers_providers.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/manage_account_data_providers.dart';

class _PendingWritesInteractor implements UpdateLocalSettingsInteractor {
  final writes = <Completer<Either<Failure, Success>>>[];

  @override
  Stream<Either<Failure, Success>> execute(PreferencesConfig preferencesConfig) {
    final write = Completer<Either<Failure, Success>>();
    writes.add(write);
    return Stream.fromFuture(write.future);
  }
}

void main() {
  late ProviderContainer container;

  Future<void> setUpWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    final sharedPreferences = await SharedPreferences.getInstance();
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPreferences),
    ]);
    addTearDown(container.dispose);
  }

  test('WHEN nothing is stored THEN the app follows the system', () async {
    await setUpWith({});

    expect(container.read(appearanceProvider), ThemeMode.system);
  });

  test('WHEN dark was stored THEN the first read is dark', () async {
    await setUpWith({
      'PREFERENCES_SETTING_${AppearanceConfig.keySuffix}':
          jsonEncode(AppearanceConfig(themeMode: ThemeMode.dark).toJson()),
    });

    expect(container.read(appearanceProvider), ThemeMode.dark);
  });

  test('WHEN a mode is selected THEN it applies and is stored', () async {
    await setUpWith({});

    await container.read(appearanceProvider.notifier).select(ThemeMode.light);

    expect(container.read(appearanceProvider), ThemeMode.light);
    expect(
      PreferencesSettingManager(container.read(sharedPreferencesProvider))
          .getAppearanceConfig()
          .themeMode,
      ThemeMode.light,
    );
  });

  group('WHEN a write fails', () {
    late _PendingWritesInteractor interactor;
    final failed = Left<Failure, Success>(
      UpdateLocalSettingsFailure(exception: Exception('disk full')),
    );

    setUp(() async {
      await setUpWith({});
      interactor = _PendingWritesInteractor();
      container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(container.read(sharedPreferencesProvider)),
        updateLocalSettingsInteractorProvider.overrideWithValue(interactor),
      ]);
      addTearDown(container.dispose);
    });

    test('THEN the latest pick rolls back to the mode before it', () async {
      final notifier = container.read(appearanceProvider.notifier);

      final pick = notifier.select(ThemeMode.dark);
      interactor.writes.single.complete(failed);
      await pick;

      expect(container.read(appearanceProvider), ThemeMode.system);
    });

    test('THEN two failed picks in a row roll back to the stored mode', () async {
      final notifier = container.read(appearanceProvider.notifier);

      final first = notifier.select(ThemeMode.dark);
      final second = notifier.select(ThemeMode.light);
      interactor.writes.first.complete(failed);
      interactor.writes.last.complete(failed);
      await Future.wait([first, second]);

      expect(container.read(appearanceProvider), ThemeMode.system);
    });

    test('SHOULD NOT roll back a newer pick of the same mode', () async {
      final notifier = container.read(appearanceProvider.notifier);

      final first = notifier.select(ThemeMode.dark);
      unawaited(notifier.select(ThemeMode.light));
      unawaited(notifier.select(ThemeMode.dark));
      interactor.writes.first.complete(failed);
      await first;

      expect(container.read(appearanceProvider), ThemeMode.dark);
    });
  });
}
