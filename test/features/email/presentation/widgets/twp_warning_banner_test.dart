import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/presentation/providers/twp_warning_notifier.dart';
import 'package:tmail_ui_user/features/email/presentation/riverpod_widgets/twp_warning_state_bridge.dart';
import 'package:tmail_ui_user/features/email/presentation/widgets/twp_warning_banner.dart';

import '../../../../fixtures/widget_fixtures.dart';

void main() {
  late ProviderContainer container;
  late ProviderSubscription<TwpWarningState> subscription;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    subscription = container.listen(
      twpWarningNotifierProvider,
      (_, __) {},
    );
    addTearDown(subscription.close);
  });

  Future<void> pumpBanner(
    WidgetTester tester,
    List<TwpWarning> warnings,
    {Future<void> Function(EmailId, TwpWarning)? onDismiss}
  ) async {
    await tester.pumpWidget(WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: onDismiss == null
          ? const TwpWarningBanner()
          : TwpWarningDismissScope(
              onDismiss: onDismiss,
              child: const TwpWarningBanner(),
            ),
    ));
    container.read(twpWarningNotifierProvider.notifier).setWarnings(
      EmailId(Id('email-id')),
      warnings,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders nothing without warnings', (tester) async {
    await pumpBanner(tester, const []);

    expect(find.byType(LinagoraAlert), findsNothing);
  });

  testWidgets('renders every severity in server order', (tester) async {
    await pumpBanner(tester, [
      TwpWarning.parse('level:info code:unknown Information', 0),
      TwpWarning.parse('level:warn code:unknown Warning', 1),
      TwpWarning.parse('level:error code:unknown Error', 2),
    ]);

    final alerts = tester.widgetList<LinagoraAlert>(
      find.byType(LinagoraAlert),
    ).toList();
    expect(alerts.map((alert) => alert.message), [
      'Information',
      'Warning',
      'Error',
    ]);
    expect(alerts.map((alert) => alert.color), [
      LinagoraAlertColor.primary,
      LinagoraAlertColor.warning,
      LinagoraAlertColor.error,
    ]);
  });

  testWidgets('prefers localized text for a known warning code', (
    tester,
  ) async {
    await pumpBanner(tester, [
      TwpWarning.parse(
        'level:error code:virus Server fallback must not be shown',
        0,
      ),
    ]);

    final alert = tester.widget<LinagoraAlert>(find.byType(LinagoraAlert));
    expect(alert.message, 'This email has a virus in its attachments.');
    expect(find.text('Server fallback must not be shown'), findsNothing);
  });

  testWidgets('matches a known warning code regardless of case', (
    tester,
  ) async {
    await pumpBanner(tester, [
      TwpWarning.parse('level:warn code:SUSPICIOUS-SENDER Fallback', 0),
    ]);

    final alert = tester.widget<LinagoraAlert>(find.byType(LinagoraAlert));
    expect(
      alert.message,
      'This email is from an external sender imitating known users. '
      'Double-check the email address.',
    );
  });

  for (final tc in [
    (
      header: 'organizer=<boss@example.com>; sender=<intruder@example.org>',
      message: 'This invitation claims to be organized by boss@example.com '
          'but was sent by intruder@example.org. Accept it only if you trust '
          'the sender.',
    ),
    (
      header: 'sender=<intruder@example.org>',
      message: 'This invitation was sent by intruder@example.org, who is not '
          'its organizer. Accept it only if you trust the sender.',
    ),
    (
      header: 'organizer=<boss@example.com>',
      message: 'This invitation was not sent by its organizer. Accept it only '
          'if you trust the sender.',
    ),
  ]) {
    testWidgets(
      'names the calendar sender mismatch addresses for "${tc.header}"',
      (tester) async {
        await tester.pumpWidget(WidgetFixtures.makeTestableWidget(
          providerContainer: container,
          child: TwpWarningStateBridge(
            contentEmail: Email(
              id: EmailId(Id('email-id')),
              individualHeaders: {
                IndividualHeaderIdentifier.asText(twpMessageHeaderName).all():
                    AllHeaderValue.fromTexts(const [
                  'level:warn code:Calendar-Sender-Mismatch Server text',
                ]),
                IndividualHeaderIdentifier.asText(
                  calendarSenderMismatchHeaderName,
                ): TextHeaderValue(tc.header),
              },
            ),
            currentEmail: null,
            child: const TwpWarningBanner(),
          ),
        ));
        await tester.pumpAndSettle();

        final alert = tester.widget<LinagoraAlert>(find.byType(LinagoraAlert));
        expect(alert.message, tc.message);
      },
    );
  }

  testWidgets('says the organizer did not send it without the mismatch header', (
    tester,
  ) async {
    await pumpBanner(tester, [
      TwpWarning.parse('level:warn code:calendar-sender-mismatch Server text', 0),
    ]);

    final alert = tester.widget<LinagoraAlert>(find.byType(LinagoraAlert));
    expect(
      alert.message,
      'This invitation was not sent by its organizer. Accept it only if you '
      'trust the sender.',
    );
  });

  testWidgets('bridge without a dismiss handler shows no close action', (
    tester,
  ) async {
    final emailId = EmailId(Id('email-id'));
    await tester.pumpWidget(WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: TwpWarningStateBridge(
        contentEmail: Email(
          id: emailId,
          individualHeaders: {
            IndividualHeaderIdentifier.asText(twpMessageHeaderName).all():
                const AllHeaderValue([
              TextHeaderValue('level:error code:unknown Warning'),
            ]),
          },
        ),
        currentEmail: PresentationEmail(id: emailId),
        child: const TwpWarningBanner(),
      ),
    ));
    await tester.pumpAndSettle();

    final alert = tester.widget<LinagoraAlert>(find.byType(LinagoraAlert));
    expect(alert.onClose, isNull);
  });

  testWidgets('keyword-only updates do not rebuild parsed warnings', (
    tester,
  ) async {
    final emailId = EmailId(Id('email-id'));
    final contentEmail = Email(
      id: emailId,
      individualHeaders: {
        IndividualHeaderIdentifier.asText(twpMessageHeaderName).all():
            const AllHeaderValue([
          TextHeaderValue('level:error code:unknown Warning'),
        ]),
      },
    );
    Widget bridgeFor(PresentationEmail currentEmail) =>
        WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: TwpWarningStateBridge(
        contentEmail: contentEmail,
        currentEmail: currentEmail,
        child: const TwpWarningBanner(),
      ),
    );

    await tester.pumpWidget(bridgeFor(PresentationEmail(id: emailId)));
    await tester.pumpAndSettle();
    final parsedWarnings = container
        .read(twpWarningNotifierProvider)
        .warnings;

    await tester.pumpWidget(bridgeFor(PresentationEmail(
      id: emailId,
      keywords: {KeyWordIdentifier.emailSeen: true},
    )));
    await tester.pumpAndSettle();

    expect(
      identical(
        container.read(twpWarningNotifierProvider).warnings,
        parsedWarnings,
      ),
      isTrue,
    );
  });

  testWidgets('hides a warning dismissed by a live keyword', (tester) async {
    final warning = TwpWarning.parse('level:error code:virus Virus', 0);
    container.read(twpWarningNotifierProvider.notifier)
      ..setWarnings(EmailId(Id('email-id')), [warning])
      ..setKeywords({
        KeyWordIdentifierExtension.twpWarningDismissed(warning): true,
      });

    await tester.pumpWidget(WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: const TwpWarningBanner(),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(LinagoraAlert), findsNothing);
  });

  testWidgets('routes close through the bridge scope with the owning email', (
    tester,
  ) async {
    final warning = TwpWarning.parse('level:error code:unknown Warning', 0);
    EmailId? dismissedEmailId;
    TwpWarning? dismissedWarning;
    await pumpBanner(
      tester,
      [warning],
      onDismiss: (emailId, warning) async {
        dismissedEmailId = emailId;
        dismissedWarning = warning;
      },
    );

    tester.widget<LinagoraAlert>(find.byType(LinagoraAlert)).onClose!();
    await tester.pump();

    expect(dismissedEmailId, EmailId(Id('email-id')));
    expect(dismissedWarning, warning);
  });

  testWidgets('does not apply a completed dismissal after switching email', (
    tester,
  ) async {
    final completer = Completer<bool>();
    final headerId = IndividualHeaderIdentifier
        .asText(twpMessageHeaderName)
        .all();
    final firstEmailId = EmailId(Id('first-email'));
    final secondEmailId = EmailId(Id('second-email'));
    final contentHeader = {
      headerId: const AllHeaderValue([
        TextHeaderValue('level:error code:unknown Warning'),
      ]),
    };
    Widget bridgeFor(EmailId emailId) => WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: TwpWarningStateBridge(
        contentEmail: Email(id: emailId, individualHeaders: contentHeader),
        currentEmail: PresentationEmail(id: emailId),
        onDismiss: (_, __) => completer.future,
        child: const TwpWarningBanner(),
      ),
    );

    await tester.pumpWidget(bridgeFor(firstEmailId));
    await tester.pumpAndSettle();
    tester.widget<LinagoraAlert>(find.byType(LinagoraAlert)).onClose!();
    await tester.pump();

    await tester.pumpWidget(bridgeFor(secondEmailId));
    await tester.pumpAndSettle();
    completer.complete(true);
    await tester.pump();

    expect(
      container.read(twpWarningNotifierProvider).emailId,
      secondEmailId,
    );
    expect(find.byType(LinagoraAlert), findsOneWidget);
  });

  testWidgets('keeps a live dismissal when keywords arrive before content', (
    tester,
  ) async {
    final headerId = IndividualHeaderIdentifier
        .asText(twpMessageHeaderName)
        .all();
    final firstEmailId = EmailId(Id('first-email'));
    final secondEmailId = EmailId(Id('second-email'));
    final warning = TwpWarning.parse(
      'level:error code:unknown Warning',
      0,
    );
    final contentHeader = {
      headerId: const AllHeaderValue([
        TextHeaderValue('level:error code:unknown Warning'),
      ]),
    };
    final secondCurrentEmail = PresentationEmail(
      id: secondEmailId,
      keywords: {
        KeyWordIdentifierExtension.twpWarningDismissed(warning): true,
      },
    );
    Widget bridgeFor(EmailId contentEmailId, PresentationEmail currentEmail) =>
        WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: TwpWarningStateBridge(
        contentEmail: Email(
          id: contentEmailId,
          individualHeaders: contentHeader,
        ),
        currentEmail: currentEmail,
        child: const TwpWarningBanner(),
      ),
    );

    await tester.pumpWidget(bridgeFor(
      firstEmailId,
      PresentationEmail(id: firstEmailId),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(LinagoraAlert), findsOneWidget);

    await tester.pumpWidget(bridgeFor(firstEmailId, secondCurrentEmail));
    await tester.pumpAndSettle();
    await tester.pumpWidget(bridgeFor(secondEmailId, secondCurrentEmail));
    await tester.pumpAndSettle();

    expect(find.byType(LinagoraAlert), findsNothing);
  });
}
