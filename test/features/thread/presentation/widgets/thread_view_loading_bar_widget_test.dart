import 'package:core/presentation/state/success.dart';
import 'package:core/presentation/views/loading/cupertino_loading_widget.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tmail_ui_user/features/thread/domain/state/get_all_email_state.dart';
import 'package:tmail_ui_user/features/thread/presentation/widgets/thread_view_loading_bar_widget.dart';

void main() {
  Widget makeTestableWidget({required Success state, required bool isListEmpty}) {
    return MaterialApp(
      home: Scaffold(
        body: ThreadViewLoadingBarWidget(
          viewState: Right(state),
          isListEmpty: isListEmpty,
        ),
      ),
    );
  }

  group('ThreadViewLoadingBarWidget', () {
    testWidgets('should show the spinner while loading when the list already has emails', (tester) async {
      await tester.pumpWidget(makeTestableWidget(state: GetAllEmailLoading(), isListEmpty: false));

      expect(find.byType(CupertinoLoadingWidget), findsOneWidget);
    });

    testWidgets('should not show the spinner while loading when the list is empty', (tester) async {
      await tester.pumpWidget(makeTestableWidget(state: GetAllEmailLoading(), isListEmpty: true));

      expect(find.byType(CupertinoLoadingWidget), findsNothing);
    });

    testWidgets('should not show the spinner when not loading', (tester) async {
      await tester.pumpWidget(makeTestableWidget(state: UIState.idle, isListEmpty: false));

      expect(find.byType(CupertinoLoadingWidget), findsNothing);
    });
  });
}
