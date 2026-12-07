import 'package:core/presentation/state/success.dart';
import 'package:core/presentation/views/loading/cupertino_loading_widget.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/base/widget/list_skeleton.dart';
import 'package:tmail_ui_user/features/mailbox/domain/state/get_all_mailboxes_state.dart';
import 'package:tmail_ui_user/features/mailbox/presentation/widgets/mailbox_loading_bar_widget.dart';

import '../../../../fixtures/widget_fixtures.dart';

void main() {
  _mailboxLoadingBarTests();
}

Future<void> pumpLoadingBar(WidgetTester tester, Widget loadingBar) async {
  await tester.pumpWidget(WidgetFixtures.makeTestableWidget(child: loadingBar));
  // The localizations load asynchronously before the home is built.
  await tester.pump();
}

void _mailboxLoadingBarTests() {
  group('MailboxLoadingBarWidget', () {
    testWidgets('should show the tree skeleton while loading an empty tree', (
      tester,
    ) async {
      await pumpLoadingBar(
        tester,
        MailboxLoadingBarWidget(
          viewState: Right(GetAllMailboxLoading()),
          isTreeEmpty: true,
        ),
      );

      expect(find.byType(ListSkeleton), findsOneWidget);
      expect(find.byType(CupertinoLoadingWidget), findsNothing);
    });

    testWidgets(
      'should keep the spinner while loading a tree already on screen',
      (tester) async {
        await pumpLoadingBar(
          tester,
          MailboxLoadingBarWidget(viewState: Right(GetAllMailboxLoading())),
        );

        expect(find.byType(CupertinoLoadingWidget), findsOneWidget);
        expect(find.byType(ListSkeleton), findsNothing);
      },
    );

    testWidgets('should show nothing when not loading', (tester) async {
      await pumpLoadingBar(
        tester,
        MailboxLoadingBarWidget(
          viewState: Right(UIState.idle),
          isTreeEmpty: true,
        ),
      );

      expect(find.byType(ListSkeleton), findsNothing);
      expect(find.byType(CupertinoLoadingWidget), findsNothing);
    });
  });
}
