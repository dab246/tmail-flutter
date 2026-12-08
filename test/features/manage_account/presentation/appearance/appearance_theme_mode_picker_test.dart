import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_portal/flutter_portal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tmail_ui_user/features/manage_account/data/local/preferences_setting_manager.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/appearance/widgets/appearance_theme_mode_picker.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/appearance_provider.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/providers/local/local_cache_managers_providers.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

void main() {
  late SharedPreferences sharedPreferences;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sharedPreferences = await SharedPreferences.getInstance();
    Get.put(ImagePaths());
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sharedPreferences),
    ]);
  });

  tearDown(() {
    container.dispose();
    Get.reset();
  });

  Future<void> pumpPicker(WidgetTester tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: ThemeUtils.buildAppTheme(Brightness.light),
          darkTheme: ThemeUtils.buildAppTheme(Brightness.dark),
          themeMode: ref.watch(appearanceProvider),
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: LocalizationService.supportedLocales,
          locale: LocalizationService.defaultLocale,
          home: const Portal(child: Scaffold(body: AppearanceThemeModePicker())),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Brightness appBrightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(AppearanceThemeModePicker))).brightness;

  Future<void> choose(WidgetTester tester, ThemeMode themeMode) async {
    await tester.tap(find.byKey(AppearanceThemeModePicker.dropDownKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppearanceThemeModePicker.itemKey(themeMode)));
    await tester.pumpAndSettle();
  }

  Finder menuItems() => find.byKey(AppearanceThemeModePicker.itemKey(ThemeMode.light));

  ThemeMode storedThemeMode() =>
      PreferencesSettingManager(sharedPreferences).getAppearanceConfig().themeMode;

  testWidgets('WHEN nothing is stored THEN the dropdown shows the device setting and stays closed',
      (tester) async {
    await pumpPicker(tester);

    expect(
      (find.text('Dynamic (device settings)').evaluate().length, menuItems().evaluate().length),
      (1, 0),
    );
  });

  testWidgets('WHEN the dropdown is tapped THEN the three modes are listed in order', (tester) async {
    await pumpPicker(tester);

    await tester.tap(find.byKey(AppearanceThemeModePicker.dropDownKey));
    await tester.pumpAndSettle();

    final top = [ThemeMode.light, ThemeMode.dark, ThemeMode.system]
        .map((mode) => tester.getTopLeft(find.byKey(AppearanceThemeModePicker.itemKey(mode))).dy)
        .toList();
    expect(top[0] < top[1] && top[1] < top[2], isTrue);
  });

  testWidgets('WHEN the user taps outside the open menu THEN it closes and nothing changes',
      (tester) async {
    await pumpPicker(tester);

    await tester.tap(find.byKey(AppearanceThemeModePicker.dropDownKey));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 590));
    await tester.pumpAndSettle();

    expect((menuItems().evaluate().length, container.read(appearanceProvider)), (0, ThemeMode.system));
  });

  testWidgets('WHEN Dark is tapped THEN the app turns dark at once and the choice is stored',
      (tester) async {
    await pumpPicker(tester);

    await choose(tester, ThemeMode.dark);

    expect(
      (appBrightness(tester), storedThemeMode(), menuItems().evaluate().length),
      (Brightness.dark, ThemeMode.dark, 0),
    );
    expect(find.text('Dark mode'), findsOneWidget);
  });

  testWidgets('WHEN Light is tapped after Dark THEN the app turns light again', (tester) async {
    await pumpPicker(tester);

    await choose(tester, ThemeMode.dark);
    await choose(tester, ThemeMode.light);

    expect((appBrightness(tester), storedThemeMode()), (Brightness.light, ThemeMode.light));
  });
}
