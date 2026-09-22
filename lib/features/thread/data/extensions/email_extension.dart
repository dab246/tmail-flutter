import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/mailbox/mailbox.dart';
import 'package:tmail_ui_user/features/thread/data/model/email_cache.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/map_keywords_extension.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/email_address_extension.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/map_mailbox_id_extension.dart';

extension EmailExtension on Email {

  EmailCache toEmailCache() {
    return EmailCache(
      id!.id.value,
      keywords: keywords?.toMapString(),
      size: size?.value.round(),
      receivedAt: receivedAt?.value,
      hasAttachment: hasAttachment,
      preview: preview,
      subject: subject,
      sentAt: sentAt?.value,
      from: from?.map((emailAddress) => emailAddress.toEmailAddressHiveCache()).toList(),
      to: to?.map((emailAddress) => emailAddress.toEmailAddressHiveCache()).toList(),
      cc: cc?.map((emailAddress) => emailAddress.toEmailAddressHiveCache()).toList(),
      bcc: bcc?.map((emailAddress) => emailAddress.toEmailAddressHiveCache()).toList(),
      replyTo: replyTo?.map((emailAddress) => emailAddress.toEmailAddressHiveCache()).toList(),
      mailboxIds: mailboxIds?.toMapString(),
      threadId: threadId?.id.value,
      blobId: blobId?.value,
      individualHeaders: _individualHeadersToCache(),
      messageId: messageId?.ids.toList(),
      references: references?.ids.toList(),
    );
  }

  Map<String, dynamic>? _individualHeadersToCache() {
    final cachedHeaders = <String, dynamic>{};
    individualHeaders.forEach((identifier, headerValue) {
      if (headerValue is TextHeaderValue && headerValue.value != null) {
        cachedHeaders[identifier.value] = headerValue.value;
      } else if (headerValue is RawHeaderValue && headerValue.value != null) {
        cachedHeaders[identifier.value] = headerValue.value;
      } else if (headerValue is AllHeaderValue) {
        cachedHeaders[identifier.value] = headerValue.values
            .whereType<TextHeaderValue>()
            .map((value) => value.value)
            .whereType<String>()
            .toList();
      }
    });
    return cachedHeaders.isEmpty ? null : cachedHeaders;
  }

  bool belongTo(MailboxId mailboxId) {
    return mailboxIds != null
      && mailboxIds!.containsKey(mailboxId)
      && mailboxIds![mailboxId] == true;
  }
}
