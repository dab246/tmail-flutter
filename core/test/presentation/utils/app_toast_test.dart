import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:core/presentation/utils/app_toast.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:linagora_design_flutter/twake_ui/twake_ui_colors.dart';

class MockResponsiveUtils extends Mock implements ResponsiveUtils {
  @override
  double getMaxWidthToast(BuildContext context) => 300;
}

void main() {
  group('AppToast - showToastMessageWithMultipleActions', () {
    late AppToast appToast;
    late MockResponsiveUtils mockResponsiveUtils;

    setUp(() {
      appToast = AppToast();
      mockResponsiveUtils = MockResponsiveUtils();
      Get.put<ResponsiveUtils>(mockResponsiveUtils);
    });

    tearDown(() {
      Get.reset();
    });

    testWidgets(
      'should show action button '
      'when actionName is provided and trigger callback when tapped',
    (WidgetTester tester) async {
      await tester.runAsync(() async {
        var callbackTriggered = false;
      
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return TextButton(
                    onPressed: () {
                      appToast.showToastMessageWithMultipleActions(
                        context,
                        'Test message',
                        actions: [
                          (
                            actionName: 'Retry',
                            onActionClick: () {
                              callbackTriggered = true;
                            },
                            actionIcon: null,
                          ),
                        ],
                      );
                    },
                    child: const Text('Show toast'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show toast'));
        await tester.pump();

        expect(find.text('Retry'), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pump();

        expect(callbackTriggered, true);
      });
    });

    testWidgets('SHOULD keep the action icon white in dark theme', (tester) async {
      await tester.runAsync(() async {
        const iconKey = Key('action_icon');
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeUtils.buildAppTheme(Brightness.dark),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => appToast.showToastMessageWithMultipleActions(
                    context,
                    'Test message',
                    actions: [
                      (actionName: 'Undo', onActionClick: () {}, actionIcon: const SizedBox(key: iconKey)),
                    ],
                  ),
                  child: const Text('Show toast'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show toast'));
        await tester.pump();

        final filter = tester.widget<ColorFiltered>(
          find.ancestor(of: find.byKey(iconKey), matching: find.byType(ColorFiltered)).first,
        );
        expect(filter.colorFilter, ColorFilter.mode(TwakeUiColors.light.primary.contrastText, BlendMode.srcIn));
      });
    });

    testWidgets('SHOULD keep the default message readable on the dark panel', (tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeUtils.buildAppTheme(Brightness.dark),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => appToast.showToastMessageWithMultipleActions(
                    context,
                    'Test message',
                    actions: [(actionName: 'Undo', onActionClick: () {}, actionIcon: null)],
                  ),
                  child: const Text('Show toast'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Show toast'));
        await tester.pump();

        final message = tester.widget<Text>(find.text('Test message'));
        expect(message.style?.color, TwakeUiColors.dark.primary.main);
      });
    });
  });
}