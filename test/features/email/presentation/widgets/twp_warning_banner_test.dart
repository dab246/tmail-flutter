import 'package:flutter/widgets.dart';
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
  ) async {
    await tester.pumpWidget(WidgetFixtures.makeTestableWidget(
      providerContainer: container,
      child: const TwpWarningBanner(),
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
}
