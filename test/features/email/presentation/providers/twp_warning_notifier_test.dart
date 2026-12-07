import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/presentation/providers/twp_warning_notifier.dart';

void main() {
  late ProviderContainer container;
  late ProviderSubscription<TwpWarningState> subscription;
  late TwpWarningNotifier notifier;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    subscription = container.listen(
      twpWarningNotifierProvider,
      (_, __) {},
    );
    addTearDown(subscription.close);
    notifier = container.read(twpWarningNotifierProvider.notifier);
  });

  test('sets the owning email and warnings atomically', () {
    final emailId = EmailId(Id('email-id'));
    final warnings = [
      TwpWarning.parse('level:error code:virus Virus found', 0),
    ];

    notifier.setWarnings(emailId, warnings);

    final state = container.read(twpWarningNotifierProvider);
    expect(state.emailId, emailId);
    expect(state.warnings, warnings);
  });

  test('keyword-only updates preserve the loaded warnings', () {
    final emailId = EmailId(Id('email-id'));
    final warnings = [
      TwpWarning.parse('level:error code:virus Virus found', 0),
    ];
    notifier.setWarnings(emailId, warnings);

    notifier.setKeywords({
      KeyWordIdentifier('twp-warning-dismissed-virus'): true,
      KeyWordIdentifier('twp-warning-dismissed-not-active'): false,
      KeyWordIdentifier(r'$seen'): true,
    });

    final state = container.read(twpWarningNotifierProvider);
    expect(state.emailId, emailId);
    expect(state.warnings, warnings);
    expect(
      state.dismissedKeywords,
      {'twp-warning-dismissed-virus'},
    );
  });

  test('clearing warnings also clears their owning email only', () {
    notifier.setWarnings(
      EmailId(Id('email-id')),
      [TwpWarning.parse('Warning', 0)],
    );
    notifier.setKeywords({
      KeyWordIdentifier('twp-warning-dismissed-warning'): true,
    });

    notifier.clearWarnings();

    final state = container.read(twpWarningNotifierProvider);
    expect(state.emailId, isNull);
    expect(state.warnings, isEmpty);
    expect(state.dismissedKeywords, isNotEmpty);
  });

  test('does not notify listeners when dismissed keywords are unchanged', () {
    var notifications = 0;
    final listener = container.listen(
      twpWarningNotifierProvider,
      (_, __) => notifications++,
    );
    addTearDown(listener.close);

    notifier.setKeywords({KeyWordIdentifier.emailSeen: true});

    expect(notifications, 0);
  });

  test('releases state after the last listener is removed', () async {
    final disposableContainer = ProviderContainer();
    addTearDown(disposableContainer.dispose);
    final listener = disposableContainer.listen(
      twpWarningNotifierProvider,
      (_, __) {},
    );
    disposableContainer
        .read(twpWarningNotifierProvider.notifier)
        .setWarnings(
          EmailId(Id('email-id')),
          [TwpWarning.parse('Warning', 0)],
        );
    expect(disposableContainer.exists(twpWarningNotifierProvider), isTrue);

    listener.close();
    await disposableContainer.pump();

    expect(disposableContainer.exists(twpWarningNotifierProvider), isFalse);
  });

  test('live keyword refresh does not drop an optimistic dismissal', () {
    final warning = TwpWarning.parse('level:error code:virus Virus', 0);
    notifier.setWarnings(EmailId(Id('email-id')), [warning]);

    notifier.markDismissed(warning);
    notifier.setKeywords({KeyWordIdentifier.emailSeen: true});

    expect(
      container.read(twpWarningNotifierProvider).dismissedKeywords,
      {KeyWordIdentifierExtension.twpWarningDismissed(warning).value},
    );
  });

  test('switching email clears dismissals owned by the previous email', () {
    final warning = TwpWarning.parse('level:error code:virus Virus', 0);
    notifier.setWarnings(EmailId(Id('first')), [warning]);
    notifier.markDismissed(warning);

    notifier.setWarnings(EmailId(Id('second')), [warning]);

    expect(
      container.read(twpWarningNotifierProvider).dismissedKeywords,
      isEmpty,
    );
  });

  test('reloading the same email preserves its optimistic dismissal', () {
    final emailId = EmailId(Id('email-id'));
    final warning = TwpWarning.parse('level:error code:virus Virus', 0);
    notifier.setWarnings(emailId, [warning]);
    notifier.markDismissed(warning);

    notifier.clearWarnings();
    notifier.setWarnings(emailId, [warning]);

    expect(
      container.read(twpWarningNotifierProvider).dismissedKeywords,
      {KeyWordIdentifierExtension.twpWarningDismissed(warning).value},
    );
  });

  test('keeps the calendar sender mismatch until the warnings are cleared', () {
    final emailId = EmailId(Id('email-id'));
    const mismatch = CalendarSenderMismatch(sender: 'intruder@example.org');

    notifier.setWarnings(
      emailId,
      [TwpWarning.parse('level:warn code:calendar-sender-mismatch Text', 0)],
      calendarSenderMismatch: mismatch,
    );
    notifier.setKeywords({KeyWordIdentifier('twp-warning-dismissed-0'): true});
    expect(
      container.read(twpWarningNotifierProvider).calendarSenderMismatch,
      mismatch,
    );

    notifier.clearWarnings();
    expect(
      container.read(twpWarningNotifierProvider).calendarSenderMismatch,
      const CalendarSenderMismatch(),
    );
  });
}
