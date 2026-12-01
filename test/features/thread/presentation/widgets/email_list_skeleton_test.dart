import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/views/loading/skeleton_shimmer.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/thread/presentation/styles/item_email_tile_styles.dart';
import 'package:tmail_ui_user/features/thread/presentation/widgets/email_list_skeleton.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations_delegate.dart';
import 'package:tmail_ui_user/main/localizations/localization_service.dart';

void main() {
  Widget makeTestableWidget() {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LocalizationService.supportedLocales,
      locale: LocalizationService.defaultLocale,
      home: Scaffold(body: EmailListSkeleton(responsiveUtils: ResponsiveUtils())),
    );
  }

  Future<void> pumpUntilMounted(WidgetTester tester) async {
    await tester.pumpWidget(makeTestableWidget());
    // The localizations load asynchronously before the home is built.
    await tester.pump();
    expect(find.byType(EmailListSkeleton), findsOneWidget);
  }

  Finder findAvatars(double size) => find.byWidgetPredicate(
        (widget) => widget is SkeletonBox && widget.shape == BoxShape.circle && widget.width == size,
      );

  group('EmailListSkeleton', () {
    testWidgets('should not show any row before the delay', (tester) async {
      await pumpUntilMounted(tester);

      expect(find.byType(SkeletonBox), findsNothing);
    });

    Future<void> pumpAtWidth(WidgetTester tester, double width, {required bool isWeb}) async {
      PlatformInfo.isTestingForWeb = isWeb;
      addTearDown(() => PlatformInfo.isTestingForWeb = false);
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpUntilMounted(tester);
      await tester.pump(SkeletonAfterDelay.defaultDelay);
      expect(tester.takeException(), isNull);
    }

    for (final width in [400.0, 1600.0]) {
      testWidgets('should show the three-line app rows on the mobile app at $width px', (tester) async {
        await pumpAtWidth(tester, width, isWeb: false);

        expect(findAvatars(ItemEmailTileStyles.avatarIconSize), findsWidgets);
        expect(findAvatars(32), findsNothing);
      });
    }

    testWidgets('should show the three-line web rows on web below desktop width', (tester) async {
      await pumpAtWidth(tester, 400, isWeb: true);

      expect(findAvatars(48), findsWidgets);
      expect(findAvatars(ItemEmailTileStyles.avatarIconSize), findsNothing);
    });

    for (final (width, padding) in [(400.0, 12.0), (700.0, 24.0)]) {
      testWidgets('should space the web rows like the real ones at $width px', (tester) async {
        await pumpAtWidth(tester, width, isWeb: true);

        expect(
          tester.widget<ListView>(find.byType(ListView)).padding,
          EdgeInsets.symmetric(horizontal: padding),
        );
        final avatar = findAvatars(48).first;
        final row = find.ancestor(of: avatar, matching: find.byType(Row)).first;
        expect(tester.getTopLeft(find.descendant(of: row, matching: find.byType(Column))).dx -
            tester.getTopRight(avatar).dx, 12);
      });
    }

    testWidgets('should show the one-line rows on web desktop', (tester) async {
      await pumpAtWidth(tester, 1600, isWeb: true);

      expect(findAvatars(32), findsWidgets);
      expect(findAvatars(48), findsNothing);
    });
  });
}
