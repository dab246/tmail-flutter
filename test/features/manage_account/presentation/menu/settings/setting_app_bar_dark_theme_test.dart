import 'package:core/presentation/extensions/color_extension.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/menu/settings/setting_first_level_app_bar.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/menu/settings/universal_setting_app_bar.dart';
import 'package:tmail_ui_user/features/manage_account/presentation/model/account_menu_item.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'first level app bar title and back icon use the primary text color in ${brightness.name} mode',
      (tester) => _expectThemedHeader(
        tester,
        brightness,
        SettingFirstLevelAppBar(
          accountMenuItem: AccountMenuItem.appearance,
          imagePaths: ImagePaths(),
          responsiveUtils: ResponsiveUtils(),
          onBackAction: () {},
        ),
      ),
    );

    testWidgets(
      'universal settings app bar title and close icon use the primary text color in ${brightness.name} mode',
      (tester) => _expectThemedHeader(
        tester,
        brightness,
        UniversalSettingAppBar(
          imagePaths: ImagePaths(),
          responsiveUtils: ResponsiveUtils(),
          onBackAction: () {},
        ),
      ),
    );
  }
}

Future<void> _expectThemedHeader(
  WidgetTester tester,
  Brightness brightness,
  Widget appBar,
) async {
  await tester.pumpWidget(MaterialApp(
    theme: ThemeUtils.buildAppTheme(brightness),
    localizationsDelegates: const [
      AppLocalizationsDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: LocalizationService.supportedLocales,
    home: Scaffold(body: appBar),
  ));
  await tester.pump();

  final primaryText = tester.element(find.byWidget(appBar)).colors.text.primary;
  final title = tester.widget<Text>(find.byType(Text).first);
  final icon = tester.widget<SvgPicture>(find.byType(SvgPicture).first);

  expect(title.style?.color, primaryText);
  expect(icon.colorFilter, primaryText.asFilter());
}
