import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/presentation/providers/twp_warning_notifier.dart';
import 'package:tmail_ui_user/features/email/presentation/widgets/twp_danger_avatar.dart';

import '../../../../fixtures/widget_fixtures.dart';

void main() {
  final openEmailId = EmailId(Id('open-email'));
  const senderAvatarKey = Key('sender_avatar');
  final badge = find.byKey(const Key('twp_danger_avatar_badge'));
  final senderAvatar = find.byKey(senderAvatarKey);

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    final subscription = container.listen(
      twpWarningNotifierProvider,
      (_, __) {},
    );
    addTearDown(subscription.close);
  });

  Future<void> pumpAvatar(
    WidgetTester tester, {
    EmailId? avatarEmailId,
    List<String> messages = const [],
  }) async {
    await tester.pumpWidget(WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: TwpDangerAvatar(
        emailId: avatarEmailId ?? openEmailId,
        size: 44,
        child: const SizedBox(key: senderAvatarKey),
      ),
    ));
    container.read(twpWarningNotifierProvider.notifier).setWarnings(
      openEmailId,
      [
        for (var index = 0; index < messages.length; index++)
          TwpWarning.parse(messages[index], index),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the badge for an error-level warning', (tester) async {
    await pumpAvatar(tester, messages: [
      'level:info code:unknown Info',
      'level:error code:virus Virus',
    ]);

    expect(badge, findsOneWidget);
    expect(senderAvatar, findsNothing);
    expect(find.bySemanticsLabel('Dangerous message'), findsOneWidget);
  });

  testWidgets('keeps the sender avatar without an error-level warning', (
    tester,
  ) async {
    await pumpAvatar(tester, messages: [
      'level:info code:unknown Info',
      'level:warn code:unknown Warning',
    ]);

    expect(badge, findsNothing);
    expect(senderAvatar, findsOneWidget);
  });

  testWidgets('keeps the sender avatar without warnings', (tester) async {
    await pumpAvatar(tester);

    expect(badge, findsNothing);
    expect(senderAvatar, findsOneWidget);
  });

  testWidgets('keeps the sender avatar of another email', (tester) async {
    await pumpAvatar(
      tester,
      avatarEmailId: EmailId(Id('other-email')),
      messages: ['level:error code:virus Virus'],
    );

    expect(badge, findsNothing);
    expect(senderAvatar, findsOneWidget);
  });

  testWidgets('drops the badge once the error warning is dismissed', (
    tester,
  ) async {
    await pumpAvatar(tester, messages: ['level:error code:virus Virus']);
    expect(badge, findsOneWidget);

    container.read(twpWarningNotifierProvider.notifier).setKeywords({
      KeyWordIdentifier('twp-warning-dismissed-0'): true,
    });
    await tester.pumpAndSettle();

    expect(badge, findsNothing);
    expect(senderAvatar, findsOneWidget);
  });
}
