
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/email/calendar_sender_mismatch.dart';
import 'package:model/email/twp_warning.dart';
import 'package:model/extensions/email_id_extensions.dart';
import 'package:tmail_ui_user/features/caching/utils/caching_constants.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/list_attachments_extension.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/list_email_header_extension.dart';
import 'package:tmail_ui_user/features/email/domain/model/detailed_email.dart';
import 'package:tmail_ui_user/features/offline_mode/model/detailed_email_hive_cache.dart';
import 'package:tmail_ui_user/features/thread/data/extensions/map_keywords_extension.dart';

extension DetailedEmailExtension on DetailedEmail {
  DetailedEmailHiveCache toHiveCache() {
    return DetailedEmailHiveCache(
      emailId: emailId.asString,
      timeSaved: createdTime,
      attachments: attachments?.toHiveCache(),
      headers: headers?.toList().toHiveCache(),
      keywords: keywords?.toMapString(),
      emailContentPath: emailContentPath,
      messageId: messageId?.ids.toList(),
      references: references?.ids.toList(),
      inlineImages: inlineImages?.toHiveCache(),
      individualHeaders: _individualHeadersToCache(),
    );
  }

  Map<String, dynamic>? _individualHeadersToCache() {
    final cachedHeaders = <String, dynamic>{
      if (sMimeStatusHeader?.value != null)
        IndividualHeaderIdentifier.sMimeStatusHeader.value:
          sMimeStatusHeader!.value,
      if (identityHeader?.value != null)
        IndividualHeaderIdentifier.identityHeader.value: identityHeader!.value,
      if (headerMdn?.value != null)
        IndividualHeaderIdentifier.headerMdn.value: headerMdn!.value,
      if (listPostHeader?.value != null)
        IndividualHeaderIdentifier.listPostHeader.value: listPostHeader!.value,
      if (twpMessages != null)
        IndividualHeaderIdentifier
            .asText(twpMessageHeaderName)
            .all()
            .value: List<String>.from(twpMessages!),
      if (calendarSenderMismatchHeader?.value != null)
        IndividualHeaderIdentifier
            .asText(calendarSenderMismatchHeaderName)
            .value: calendarSenderMismatchHeader!.value,
    };
    return cachedHeaders.isEmpty ? null : cachedHeaders;
  }

  String get newEmailFolderPath => CachingConstants.newEmailsContentFolderName;

  String get openedEmailFolderPath => CachingConstants.openedEmailContentFolderName;

  DetailedEmail fromEmailContentPath(String path) {
    return DetailedEmail(
      emailId: emailId,
      createdTime: createdTime,
      attachments: attachments,
      headers: headers,
      keywords: keywords,
      htmlEmailContent: htmlEmailContent,
      emailContentPath: path,
      messageId: messageId,
      references: references,
      inlineImages: inlineImages,
      sMimeStatusHeader: sMimeStatusHeader,
      identityHeader: identityHeader,
      headerMdn: headerMdn,
      listPostHeader: listPostHeader,
      twpMessages: twpMessages,
      calendarSenderMismatchHeader: calendarSenderMismatchHeader,
    );
  }
}
