import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:tmail_ui_user/features/whats_new/presentation/widgets/whats_new_dialog.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

import '../../../../fixtures/image_fixtures.dart';

const notes = 'Highlights of this release\n'
    '- Faster search\n'
    '\n'
    '- Dark mode';
const releaseNotesUrl = 'https://example.com/releases';

WhatsNewDialog buildDialog({
  String dialogNotes = notes,
  String? url,
  Uint8List? banner,
  VoidCallback? onDismiss,
}) =>
    WhatsNewDialog(
      notes: dialogNotes,
      releaseNotesUrl: url,
      banner: banner,
      onDismiss: onDismiss ?? () {},
      onOpenReleaseNotesLink: (_) {},
    );

Future<void> pumpDialog(WidgetTester tester, {WhatsNewDialog? dialog, double textScale = 1}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LocalizationService.supportedLocales,
      locale: LocalizationService.defaultLocale,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: dialog ?? buildDialog(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void setScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
void _contentTests() {
  testWidgets('should show the title, the paragraphs and each bullet without its dash', (tester) async {
    await pumpDialog(tester);

    expect(find.text("What's new in Twake Mail"), findsOneWidget);
    expect(find.text('Highlights of this release'), findsOneWidget);
    expect(find.text('Faster search'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('•'), findsNWidgets(2));
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('should call onDismiss when Got it is tapped', (tester) async {
    var dismissCount = 0;
    await pumpDialog(tester, dialog: buildDialog(onDismiss: () => dismissCount++));

    await tester.tap(find.byKey(WhatsNewDialog.gotItKey));

    expect(dismissCount, 1);
  });

  testWidgets('should not show the release notes link without a URL', (tester) async {
    await pumpDialog(tester);

    expect(find.byKey(WhatsNewDialog.releaseNotesLinkKey), findsNothing);
  });

  testWidgets('should open the release notes URL when the link is tapped', (tester) async {
    final openedUrls = <String>[];
    await pumpDialog(
      tester,
      dialog: WhatsNewDialog(
        notes: notes,
        releaseNotesUrl: releaseNotesUrl,
        onDismiss: () {},
        onOpenReleaseNotesLink: openedUrls.add,
      ),
    );

    await tester.tap(find.text("See everything that's new"));

    expect(openedUrls, [releaseNotesUrl]);
  });

  testWidgets('should not draw a banner without an illustration', (tester) async {
    await pumpDialog(tester);

    expect(find.byKey(WhatsNewDialog.bannerKey), findsNothing);
  });

  testWidgets('should draw the illustration in a banner above the title', (tester) async {
    await pumpDialog(tester, dialog: buildDialog(banner: ImageFixtures.onePixelPng));

    final bannerRect = tester.getRect(find.byKey(WhatsNewDialog.bannerKey));
    expect(bannerRect.bottom, lessThanOrEqualTo(tester.getRect(find.text("What's new in Twake Mail")).top));
  });

  testWidgets('should center the title, the link and Got it as on the web app', (tester) async {
    await pumpDialog(tester, dialog: buildDialog(url: releaseNotesUrl));

    final dialogCenter = tester.getCenter(find.byType(WhatsNewDialog));
    expect(tester.widget<Text>(find.text("What's new in Twake Mail")).textAlign, TextAlign.center);
    expect(tester.getCenter(find.byKey(WhatsNewDialog.releaseNotesLinkKey)).dx, moreOrLessEquals(dialogCenter.dx, epsilon: 1));
    expect(tester.getCenter(find.byKey(WhatsNewDialog.gotItKey)).dx, moreOrLessEquals(dialogCenter.dx, epsilon: 1));
  });

}

void _layoutTests() {
  final longNotes = [
    for (var i = 0; i < 30; i++)
      '- Change $i: a long sentence that has to wrap on a narrow phone screen ${'unbrokenword' * 8}',
  ].join('\n');
  const screens = {
    'small phone portrait': Size(320, 568),
    'phone landscape': Size(740, 360),
    'tablet portrait': Size(768, 1024),
    'desktop web': Size(1440, 900),
  };

  for (final screen in screens.entries) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('should fit long notes on ${screen.key} at text scale $textScale', (tester) async {
        setScreenSize(tester, screen.value);

        await pumpDialog(tester, dialog: buildDialog(dialogNotes: longNotes, url: releaseNotesUrl, banner: ImageFixtures.onePixelPng), textScale: textScale);

        expect(tester.takeException(), isNull);
        final dialogRect = tester.getRect(find.descendant(of: find.byType(WhatsNewDialog), matching: find.byType(DecoratedBox)).first);
        expect(dialogRect.width, lessThanOrEqualTo(LinagoraDialogStyle.material().maxWidth));
        final gotItRect = tester.getRect(find.byKey(WhatsNewDialog.gotItKey));
        expect(Offset.zero & screen.value, isA<Rect>().having((rect) => rect.contains(gotItRect.center), 'contains Got it', isTrue));
        expect(gotItRect.height, greaterThanOrEqualTo(tester.getSize(find.text('Got it')).height));
      });
    }
  }

  testWidgets('should scroll the notes to reach the last bullet on a small phone', (tester) async {
    setScreenSize(tester, const Size(320, 568));
    await pumpDialog(tester, dialog: buildDialog(dialogNotes: longNotes, url: releaseNotesUrl, banner: ImageFixtures.onePixelPng));

    await tester.scrollUntilVisible(find.byKey(WhatsNewDialog.releaseNotesLinkKey), 200);

    expect(tester.getRect(find.byKey(WhatsNewDialog.releaseNotesLinkKey)).bottom, lessThanOrEqualTo(568));
  });
}

void main() {
  group('content', _contentTests);
  group('layout', _layoutTests);
}
