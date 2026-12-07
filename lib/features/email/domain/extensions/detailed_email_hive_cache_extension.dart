import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/email/calendar_sender_mismatch.dart';
import 'package:model/email/twp_warning.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/list_acttachments_hive_cache_extension.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/list_email_header_hive_cache_extension.dart';
import 'package:tmail_ui_user/features/email/domain/model/detailed_email.dart';
import 'package:tmail_ui_user/features/offline_mode/model/detailed_email_hive_cache.dart';

extension DetailedEmailHiveCacheExtension on DetailedEmailHiveCache {
  DetailedEmail toDetailedEmailWithContent(String emailContent) {
    final restoredHeaders = _buildIndividualHeaders();
    return DetailedEmail(
      emailId: EmailId(Id(emailId)),
      createdTime: timeSaved,
      attachments: attachments?.toAttachment(),
      emailContentPath: emailContentPath,
      headers: headers?.toSetEmailHeader(),
      keywords: keywords != null
        ? Map.fromIterables(keywords!.keys.map((value) => KeyWordIdentifier(value)), keywords!.values)
        : null,
      htmlEmailContent: emailContent,
      messageId: messageId != null
        ? MessageIdsHeaderValue(messageId!.toSet())
        : null,
      references: references != null
        ? MessageIdsHeaderValue(references!.toSet())
        : null,
      inlineImages: inlineImages?.toAttachment(),
      sMimeStatusHeader: _textHeader(
        restoredHeaders,
        IndividualHeaderIdentifier.sMimeStatusHeader,
      ),
      identityHeader: _textHeader(
        restoredHeaders,
        IndividualHeaderIdentifier.identityHeader,
      ),
      headerMdn: _textHeader(
        restoredHeaders,
        IndividualHeaderIdentifier.headerMdn,
      ),
      listPostHeader: _textHeader(
        restoredHeaders,
        IndividualHeaderIdentifier.listPostHeader,
      ),
      twpMessages: _allTextHeaders(
        restoredHeaders,
        IndividualHeaderIdentifier.asText(twpMessageHeaderName).all(),
      ),
      calendarSenderMismatchHeader: _textHeader(
        restoredHeaders,
        IndividualHeaderIdentifier.asText(calendarSenderMismatchHeaderName),
      ),
    );
  }

  Map<IndividualHeaderIdentifier, EmailHeaderValue> _buildIndividualHeaders() {
    final restoredHeaders = <IndividualHeaderIdentifier, EmailHeaderValue>{};
    individualHeaders?.forEach((key, value) {
      final identifier = IndividualHeaderIdentifier(key);
      if (value is String) {
        restoredHeaders[identifier] = TextHeaderValue(value);
      } else if (value is List) {
        restoredHeaders[identifier] = AllHeaderValue(
          value.whereType<String>().map(TextHeaderValue.new).toList(),
        );
      }
    });
    _restoreLegacyHeader(
      restoredHeaders,
      IndividualHeaderIdentifier.sMimeStatusHeader,
      sMimeStatusHeader,
    );
    _restoreLegacyHeader(
      restoredHeaders,
      IndividualHeaderIdentifier.identityHeader,
      identityHeader,
    );
    return restoredHeaders;
  }

  void _restoreLegacyHeader(
    Map<IndividualHeaderIdentifier, EmailHeaderValue> restoredHeaders,
    IndividualHeaderIdentifier identifier,
    Map<String, String?>? legacyHeader,
  ) {
    if (individualHeaders?.containsKey(identifier.value) == true ||
        legacyHeader?.isNotEmpty != true) {
      return;
    }
    final value = legacyHeader![identifier.value] ?? legacyHeader.values.first;
    if (value != null) {
      restoredHeaders[identifier] = TextHeaderValue(value);
    }
  }

  TextHeaderValue? _textHeader(
    Map<IndividualHeaderIdentifier, EmailHeaderValue> restoredHeaders,
    IndividualHeaderIdentifier identifier,
  ) {
    final value = restoredHeaders[identifier];
    return value is TextHeaderValue ? value : null;
  }

  List<String>? _allTextHeaders(
    Map<IndividualHeaderIdentifier, EmailHeaderValue> restoredHeaders,
    IndividualHeaderIdentifier identifier,
  ) {
    final value = restoredHeaders[identifier];
    if (value is! AllHeaderValue) {
      return null;
    }
    return value.values
        .whereType<TextHeaderValue>()
        .map((header) => header.value)
        .whereType<String>()
        .toList();
  }
}
