import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/email/twp_warning.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/email_cache_extension.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/email_extension.dart';
import 'package:tmail_ui_user/features/thread/data/model/email_cache.dart';

void main() {
  final twpHeaderId = IndividualHeaderIdentifier
      .asText(twpMessageHeaderName)
      .all();

  test('writes singular and all-form headers to the consolidated field', () {
    final email = Email(id: EmailId(Id('email-id')), individualHeaders: {
      IndividualHeaderIdentifier.headerCalendarEvent:
          const TextHeaderValue('calendar'),
      IndividualHeaderIdentifier.xPriorityHeader:
          const TextHeaderValue('x-priority'),
      IndividualHeaderIdentifier.importanceHeader:
          const TextHeaderValue('importance'),
      IndividualHeaderIdentifier.priorityHeader:
          const TextHeaderValue('priority'),
      IndividualHeaderIdentifier.listUnsubscribeHeader:
          const TextHeaderValue('unsubscribe'),
      IndividualHeaderIdentifier.headerMdn:
          const TextHeaderValue('mdn@example.com'),
      IndividualHeaderIdentifier.listPostHeader:
          const TextHeaderValue('<mailto:list@example.com>'),
      twpHeaderId: const AllHeaderValue([
        TextHeaderValue('level:error code:virus Warning'),
      ]),
    });

    final cache = email.toEmailCache();
    final restored = cache.toEmail();

    expect(cache.headerCalendarEvent, isNull);
    expect(cache.xPriorityHeader, isNull);
    expect(cache.importanceHeader, isNull);
    expect(cache.priorityHeader, isNull);
    expect(cache.unsubscribeHeader, isNull);
    expect(
      cache.individualHeaders?[IndividualHeaderIdentifier.headerMdn.value],
      'mdn@example.com',
    );
    expect(cache.individualHeaders?[twpHeaderId.value],
        ['level:error code:virus Warning']);
    expect(
      restored.individualHeaders[IndividualHeaderIdentifier.headerMdn],
      const TextHeaderValue('mdn@example.com'),
    );
    expect(
      restored.individualHeaders[twpHeaderId],
      const AllHeaderValue([
        TextHeaderValue('level:error code:virus Warning'),
      ]),
    );
  });

  test('uses legacy fields only for identifiers absent from the new field', () {
    final cache = EmailCache(
      'email-id',
      headerCalendarEvent: {
        IndividualHeaderIdentifier.headerCalendarEvent.value: 'legacy-calendar',
      },
      xPriorityHeader: {
        IndividualHeaderIdentifier.xPriorityHeader.value: 'legacy-x',
      },
      importanceHeader: {
        IndividualHeaderIdentifier.importanceHeader.value: 'legacy-importance',
      },
      priorityHeader: {
        IndividualHeaderIdentifier.priorityHeader.value: 'legacy-priority',
      },
      unsubscribeHeader: {
        IndividualHeaderIdentifier.listUnsubscribeHeader.value:
            'legacy-unsubscribe',
      },
      individualHeaders: {
        IndividualHeaderIdentifier.xPriorityHeader.value: 'new-x',
        twpHeaderId.value: ['single warning'],
      },
    );

    final restored = cache.toEmail();

    expect(restored.headerCalendarEvent?.value, 'legacy-calendar');
    expect(restored.xPriorityHeader?.value, 'new-x');
    expect(restored.importanceHeader?.value, 'legacy-importance');
    expect(restored.priorityHeader?.value, 'legacy-priority');
    expect(restored.listUnsubscribeHeader?.value, 'legacy-unsubscribe');
    expect(restored.individualHeaders[twpHeaderId], isA<AllHeaderValue>());
    expect(
      (restored.individualHeaders[twpHeaderId] as AllHeaderValue).values,
      const [TextHeaderValue('single warning')],
    );
  });
}
