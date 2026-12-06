import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/button/tmail_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';
import 'package:tmail_ui_user/features/composer/presentation/controller/rich_text_web_controller.dart';
import 'package:tmail_ui_user/features/composer/presentation/model/rich_text_style_type.dart';
import 'package:tmail_ui_user/features/composer/presentation/widgets/web/toolbar_rich_text_widget.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

Future<void> _pumpToolbar(WidgetTester tester, Brightness brightness, RichTextWebController controller) async {
  await tester.pumpWidget(GetMaterialApp(
    theme: ThemeUtils.buildAppTheme(brightness),
    localizationsDelegates: const [
      AppLocalizationsDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: LocalizationService.supportedLocales,
    home: Scaffold(
      body: ToolbarRichTextWidget(richTextController: controller, imagePaths: ImagePaths()),
    ),
  ));
  await tester.pumpAndSettle();
}

Color? _backgroundOf(WidgetTester tester, RichTextStyleType style) => tester
    .widgetList<TMailButtonWidget>(find.byType(TMailButtonWidget))
    .firstWhere((button) => button.icon == style.getIcon(ImagePaths()))
    .backgroundColor;

void main() {
  late RichTextWebController controller;

  setUp(() {
    Get.put(ImagePaths());
    controller = RichTextWebController()..listTextStyleApply.add(RichTextStyleType.bold);
  });

  tearDown(() {
    controller.onClose();
    Get.reset();
  });

  for (final (brightness, colors) in [(Brightness.light, TwakeUiColors.light), (Brightness.dark, TwakeUiColors.dark)]) {
    testWidgets('marks the applied text style with a background in $brightness theme', (tester) async {
      await _pumpToolbar(tester, brightness, controller);

      expect(_backgroundOf(tester, RichTextStyleType.bold), colors.action.selected);
      expect(_backgroundOf(tester, RichTextStyleType.italic), Colors.transparent);
    });
  }
}
