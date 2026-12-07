import 'package:core/presentation/views/loading/skeleton_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/base/widget/list_skeleton.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

void main() {
  _listSkeletonTests();
}

Widget makeTestableWidget(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizationsDelegate(),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: LocalizationService.supportedLocales,
    locale: LocalizationService.defaultLocale,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

Future<void> pumpPastDelay(
  WidgetTester tester,
  Widget child, {
  double width = 800,
}) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(makeTestableWidget(child));
  // The localizations load asynchronously before the home is built.
  await tester.pump();
  await tester.pump(SkeletonAfterDelay.defaultDelay);
  expect(tester.takeException(), isNull);
}

Finder findBoxes({required BoxShape shape}) => find.byWidgetPredicate(
  (widget) => widget is SkeletonBox && widget.shape == shape,
);

void _listSkeletonTests() {
  group('ListSkeleton', () {
    testWidgets('should not show any row before the delay', (tester) async {
      await tester.pumpWidget(makeTestableWidget(const ListSkeleton.tree()));
      await tester.pump();

      expect(find.byType(SkeletonBox), findsNothing);
    });

    testWidgets('should show an icon and a name per row in the tree variant', (
      tester,
    ) async {
      await pumpPastDelay(tester, const ListSkeleton.tree(rowCount: 5));

      expect(
        find.byWidgetPredicate((w) => w is SkeletonBox && w.width == 20),
        findsNWidgets(5),
      );
      expect(findBoxes(shape: BoxShape.rectangle), findsNWidgets(10));
    });

    testWidgets('should show only lines in the paragraph variant', (
      tester,
    ) async {
      await pumpPastDelay(tester, const ListSkeleton.paragraph(rowCount: 4));

      expect(findBoxes(shape: BoxShape.rectangle), findsNWidgets(4));
      expect(findBoxes(shape: BoxShape.circle), findsNothing);
    });

    for (final width in [320.0, 1600.0]) {
      testWidgets(
        'should show an avatar and two lines per contact row at $width px',
        (tester) async {
          await pumpPastDelay(
            tester,
            const ListSkeleton.contacts(rowCount: 3),
            width: width,
          );

          expect(findBoxes(shape: BoxShape.circle), findsNWidgets(3));
          expect(findBoxes(shape: BoxShape.rectangle), findsNWidgets(6));
        },
      );
    }

    testWidgets('should be announced once as loading', (tester) async {
      await pumpPastDelay(tester, const ListSkeleton.contacts());

      expect(find.bySemanticsLabel('Loading... Please wait!'), findsOneWidget);
    });
  });
}
