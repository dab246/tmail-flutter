import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/email/calendar_sender_mismatch.dart';
import 'package:model/extensions/email_list_header_extension.dart';
import 'package:tmail_ui_user/features/thread/domain/constants/thread_constants.dart';

void main() {
  test('content fetches request MDN and List-Post individual headers', () {
    for (final properties in [
      ThreadConstants.propertiesGetEmailContent,
      ThreadConstants.propertiesGetDetailedEmail,
    ]) {
      expect(
        properties.value.contains(IndividualHeaderIdentifier.headerMdn.value),
        isTrue,
      );
      expect(
        properties.value.contains(ListHeaderIdentifier.listPost.value),
        isTrue,
      );
      expect(
        properties.value.contains(
          IndividualHeaderIdentifier.listPostHeader.value,
        ),
        isFalse,
      );
    }
  });

  test('content fetches request the calendar sender mismatch header', () {
    final headerId = IndividualHeaderIdentifier
        .asText(calendarSenderMismatchHeaderName)
        .value;
    expect(
      ThreadConstants.propertiesGetEmailContent.value.contains(headerId),
      isTrue,
    );
    expect(
      ThreadConstants.propertiesGetDetailedEmail.value.contains(headerId),
      isTrue,
    );
  });
}
