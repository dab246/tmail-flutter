import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/email/presentation/widgets/email_content_light_mode_toggle.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';

void main() {
  const toggleKey = Key('email_content_light_mode_toggle');

  const plainContent = '<p>Hello</p>';
  const authorColoredContent = '<p style="color: #102030">Hello</p>';

  Widget makeApp(Brightness brightness, {String? content = plainContent}) => MaterialApp(
        theme: ThemeUtils.buildAppTheme(brightness),
        localizationsDelegates: const [AppLocalizationsDelegate()],
        home: Scaffold(
          body: EmailContentLightModeToggle(
            content: content,
            builder: (_, forceLightContent) => Text('forceLight=$forceLightContent'),
          ),
        ),
      );

  testWidgets('SHOULD NOT show the toggle in light theme', (tester) async {
    await tester.pumpWidget(makeApp(Brightness.light));
    await tester.pumpAndSettle();

    expect(find.byKey(toggleKey), findsNothing);
    expect(find.text('forceLight=false'), findsOneWidget);
  });

  testWidgets('SHOULD switch the email between dark and light in dark theme', (tester) async {
    await tester.pumpWidget(makeApp(Brightness.dark));
    await tester.pumpAndSettle();

    expect(find.text('View in light mode'), findsOneWidget);
    expect(find.text('forceLight=false'), findsOneWidget);

    await tester.tap(find.byKey(toggleKey));
    await tester.pumpAndSettle();

    expect(find.text('View in dark mode'), findsOneWidget);
    expect(find.text('forceLight=true'), findsOneWidget);

    await tester.tap(find.byKey(toggleKey));
    await tester.pumpAndSettle();

    expect(find.text('forceLight=false'), findsOneWidget);
  });

  testWidgets('SHOULD NOT show the toggle in dark theme while the content is loading', (tester) async {
    await tester.pumpWidget(makeApp(Brightness.dark, content: null));
    await tester.pumpAndSettle();

    expect(find.byKey(toggleKey), findsNothing);
    expect(find.text('forceLight=false'), findsOneWidget);
  });

  testWidgets('SHOULD NOT show the toggle in dark theme for an email that sets its own colors', (tester) async {
    await tester.pumpWidget(makeApp(Brightness.dark, content: authorColoredContent));
    await tester.pumpAndSettle();

    expect(find.byKey(toggleKey), findsNothing);
    expect(find.text('forceLight=false'), findsOneWidget);
  });

  testWidgets('SHOULD show the toggle once the content loads in dark theme', (tester) async {
    await tester.pumpWidget(makeApp(Brightness.dark, content: null));
    await tester.pumpWidget(makeApp(Brightness.dark));
    await tester.pumpAndSettle();

    expect(find.byKey(toggleKey), findsOneWidget);
  });
}
