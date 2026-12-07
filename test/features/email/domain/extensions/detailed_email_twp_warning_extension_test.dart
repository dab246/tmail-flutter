import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/extensions/email_list_header_extension.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/detailed_email_extension.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/detailed_email_hive_cache_extension.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/email_extension.dart';
import 'package:tmail_ui_user/features/email/domain/model/detailed_email.dart';
import 'package:tmail_ui_user/features/offline_mode/model/detailed_email_hive_cache.dart';

void main() {
  test('network email carries every detailed individual header', () {
    final email = Email(
      id: EmailId(Id('email-id')),
      individualHeaders: {
        IndividualHeaderIdentifier.sMimeStatusHeader:
            const TextHeaderValue('smime'),
        IndividualHeaderIdentifier.identityHeader:
            const TextHeaderValue('identity'),
        IndividualHeaderIdentifier.headerMdn:
            const TextHeaderValue('mdn@example.com'),
        ListHeaderIdentifier.listPost:
            const RawHeaderValue(' <mailto:list@example.com>'),
        IndividualHeaderIdentifier.asText(calendarSenderMismatchHeaderName):
            const TextHeaderValue('sender=<intruder@example.org>'),
      },
    );

    final detailedEmail = email.toDetailedEmail();

    expect(detailedEmail.sMimeStatusHeader?.value, 'smime');
    expect(detailedEmail.identityHeader?.value, 'identity');
    expect(detailedEmail.headerMdn?.value, 'mdn@example.com');
    expect(detailedEmail.listPostHeader?.value, ' <mailto:list@example.com>');
    expect(
      detailedEmail.calendarSenderMismatchHeader?.value,
      'sender=<intruder@example.org>',
    );
  });

  test('keeps an all-form warning list as a list when it has one item', () {
    final detailedEmail = DetailedEmail(
      emailId: EmailId(Id('email-id')),
      createdTime: DateTime(2026),
      sMimeStatusHeader: const TextHeaderValue('smime'),
      identityHeader: const TextHeaderValue('identity'),
      headerMdn: const TextHeaderValue('mdn@example.com'),
      listPostHeader: const TextHeaderValue('<mailto:list@example.com>'),
      twpMessages: const ['level:error code:virus Virus found'],
      calendarSenderMismatchHeader:
          const TextHeaderValue('sender=<intruder@example.org>'),
    );

    final cache = detailedEmail.toHiveCache();
    final headerId = IndividualHeaderIdentifier
        .asText(twpMessageHeaderName)
        .all()
        .value;
    expect(cache.individualHeaders?[headerId], isA<List<String>>());
    expect(
      cache.individualHeaders?[
        IndividualHeaderIdentifier.sMimeStatusHeader.value
      ],
      'smime',
    );
    expect(
      cache.individualHeaders?[IndividualHeaderIdentifier.identityHeader.value],
      'identity',
    );
    expect(
      cache.individualHeaders?[IndividualHeaderIdentifier.headerMdn.value],
      'mdn@example.com',
    );
    expect(
      cache.individualHeaders?[IndividualHeaderIdentifier.listPostHeader.value],
      '<mailto:list@example.com>',
    );
    expect(cache.sMimeStatusHeader, isNull);
    expect(cache.identityHeader, isNull);

    final restored = cache.toDetailedEmailWithContent('content');
    expect(restored.sMimeStatusHeader?.value, 'smime');
    expect(restored.identityHeader?.value, 'identity');
    expect(restored.headerMdn?.value, 'mdn@example.com');
    expect(restored.listPostHeader?.value, '<mailto:list@example.com>');
    expect(
      restored.calendarSenderMismatchHeader?.value,
      'sender=<intruder@example.org>',
    );
    expect(restored.twpMessages, detailedEmail.twpMessages);
  });

  test('falls back to legacy singular fields when new entries are absent', () {
    final cache = DetailedEmailHiveCache(
      emailId: 'email-id',
      timeSaved: DateTime(2026),
      sMimeStatusHeader: {
        IndividualHeaderIdentifier.sMimeStatusHeader.value: 'legacy-smime',
      },
      identityHeader: {
        IndividualHeaderIdentifier.identityHeader.value: 'legacy-identity',
      },
      individualHeaders: {
        IndividualHeaderIdentifier.identityHeader.value: 'new-identity',
      },
    );

    final restored = cache.toDetailedEmailWithContent('content');

    expect(restored.sMimeStatusHeader?.value, 'legacy-smime');
    expect(restored.identityHeader?.value, 'new-identity');
  });

  test('ignores a malformed scalar cache value for an all-form header', () {
    final cache = DetailedEmail(
      emailId: EmailId(Id('email-id')),
      createdTime: DateTime(2026),
    ).toHiveCache();
    cache.individualHeaders = {
      IndividualHeaderIdentifier.asText(twpMessageHeaderName).all().value:
          'not-a-list',
    };

    final restored = cache.toDetailedEmailWithContent('content');

    expect(restored.twpMessages, isNull);
  });
}
