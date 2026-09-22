import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/detailed_email_extension.dart';
import 'package:tmail_ui_user/features/email/domain/extensions/detailed_email_hive_cache_extension.dart';
import 'package:tmail_ui_user/features/email/domain/model/detailed_email.dart';

void main() {
  test('keeps an all-form warning list as a list when it has one item', () {
    final detailedEmail = DetailedEmail(
      emailId: EmailId(Id('email-id')),
      createdTime: DateTime(2026),
      twpMessages: const ['level:error code:virus Virus found'],
    );

    final cache = detailedEmail.toHiveCache();
    final headerId = IndividualHeaderIdentifier
        .asText(twpMessageHeaderName)
        .all()
        .value;
    expect(cache.individualHeaders?[headerId], isA<List<String>>());

    final restored = cache.toDetailedEmailWithContent('content');
    expect(restored.twpMessages, detailedEmail.twpMessages);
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
