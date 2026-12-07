import 'package:core/presentation/state/success.dart';
import 'package:core/presentation/views/loading/cupertino_loading_widget.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/base/widget/list_skeleton.dart';
import 'package:tmail_ui_user/features/email/domain/state/get_email_content_state.dart';
import 'package:tmail_ui_user/features/email/presentation/widgets/email_view_loading_bar_widget.dart';

import '../../../../fixtures/widget_fixtures.dart';

void main() {
  _emailViewLoadingBarTests();
}

Future<void> pumpLoadingBar(WidgetTester tester, Widget loadingBar) async {
  await tester.pumpWidget(WidgetFixtures.makeTestableWidget(child: loadingBar));
  // The localizations load asynchronously before the home is built.
  await tester.pump();
}

void _emailViewLoadingBarTests() {
  group('EmailViewLoadingBarWidget', () {
    testWidgets('should show the body skeleton while the content loads', (
      tester,
    ) async {
      await pumpLoadingBar(
        tester,
        EmailViewLoadingBarWidget(viewState: Right(GetEmailContentLoading())),
      );

      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(find.byType(CupertinoLoadingWidget), findsNothing);
    });

    testWidgets('should show nothing when the content is loaded', (
      tester,
    ) async {
      await pumpLoadingBar(
        tester,
        EmailViewLoadingBarWidget(viewState: Right(UIState.idle)),
      );

      expect(find.byType(ListSkeleton), findsNothing);
    });
  });
}
