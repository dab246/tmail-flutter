import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:jmap_dart_client/jmap/mail/mailbox/mailbox.dart';
import 'package:model/extensions/email_extension.dart';
import 'package:model/mailbox/presentation_mailbox.dart';

void main() {
  group('EmailExtension::hasReadReceipt with the MDN individual header:', () {
    final inboxId = MailboxId(Id('inbox'));
    final mailboxes = {
      inboxId: PresentationMailbox(inboxId, role: PresentationMailbox.roleInbox),
    };

    Email inboxEmail({
      required Map<KeyWordIdentifier, bool> keywords,
      String? mdnHeader = 'user@example.com',
    }) => Email(
      headers: {},
      individualHeaders: {
        IndividualHeaderIdentifier.headerMdn: TextHeaderValue(mdnHeader),
      },
      keywords: keywords,
      mailboxIds: {inboxId: true},
    );

    test('is true when only the individual header asks for a receipt', () {
      expect(inboxEmail(keywords: {}).hasReadReceipt(mailboxes), isTrue);
    });

    test('is false once the receipt was sent', () {
      expect(
        inboxEmail(keywords: {KeyWordIdentifier.mdnSent: true}).hasReadReceipt(mailboxes),
        isFalse,
      );
    });

    test('is false when the fetched header is absent (null value)', () {
      expect(
        inboxEmail(keywords: {}, mdnHeader: null).hasReadReceipt(mailboxes),
        isFalse,
      );
    });

    test('is false when the fetched header is blank', () {
      expect(
        inboxEmail(keywords: {}, mdnHeader: '  ').hasReadReceipt(mailboxes),
        isFalse,
      );
    });

    test('hasRequestReadReceipt is false for an absent header', () {
      expect(
        inboxEmail(keywords: {}, mdnHeader: null).hasRequestReadReceipt,
        isFalse,
      );
    });
  });
}
