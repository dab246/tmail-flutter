import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/core/id.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:jmap_dart_client/jmap/core/patch_object.dart';
import 'package:model/model.dart';

void main() {
  group('TwpWarning.parse', () {
    test('parses every supported severity and metadata case-insensitively', () {
      final warning = TwpWarning.parse(
        'LEVEL:WARN CODE:suspicious-sender Check the address',
        4,
      );

      expect(warning.level, TwpWarningLevel.warn);
      expect(warning.code, 'suspicious-sender');
      expect(warning.fallbackText, 'Check the address');
      expect(warning.index, 4);
    });

    test('defaults unknown level and missing code without throwing', () {
      final warning = TwpWarning.parse(
        'level:critical An unstructured warning',
        0,
      );

      expect(warning.level, TwpWarningLevel.info);
      expect(warning.code, 'unknown');
      expect(warning.fallbackText, 'An unstructured warning');
    });

    test('keeps metadata-looking tokens after fallback text as text', () {
      final warning = TwpWarning.parse(
        'Fallback code:not-metadata level:error',
        0,
      );

      expect(warning.level, TwpWarningLevel.info);
      expect(warning.code, 'unknown');
      expect(
        warning.fallbackText,
        'Fallback code:not-metadata level:error',
      );
    });

    test('handles an empty header value', () {
      final warning = TwpWarning.parse('', 0);

      expect(warning.level, TwpWarningLevel.info);
      expect(warning.code, 'unknown');
      expect(warning.fallbackText, isEmpty);
    });
  });

  group('dismissal keyword', () {
    test('is the header index, whatever the content', () {
      expect(
        KeyWordIdentifierExtension.twpWarningDismissed(
          TwpWarning.parse('level:error code:SUSPICIOUS/SENDER Warning text', 3),
        ).value,
        'twp-warning-dismissed-3',
      );
    });

    test('builds the expected add-only JMAP keyword patch', () {
      final warning = TwpWarning.parse('level:error code:virus Text', 0);
      final emailId = EmailId(Id('email-id'));
      final keyword = KeyWordIdentifierExtension.twpWarningDismissed(warning);

      final update = emailId.generateMapUpdateObjectDismissTwpWarning(warning);

      expect(
        update,
        {
          emailId.id: PatchObject({keyword.generatePath(): true}),
        },
      );
    });
  });

  group('EmailExtension.twpWarnings', () {
    final headerId = IndividualHeaderIdentifier
        .asText(twpMessageHeaderName)
        .all();

    test('parses an all-form individual header in order, one warning per header', () {
      final email = Email(individualHeaders: {
        headerId: const AllHeaderValue([
          TextHeaderValue('level:info code:one First'),
          TextHeaderValue('level:info code:one First'),
          TextHeaderValue('level:error code:two Second'),
        ]),
      });

      expect(email.twpWarnings.map((warning) => warning.code), ['one', 'one', 'two']);
      expect(email.twpWarnings.map((warning) => warning.index), [0, 1, 2]);
    });

    test('does not silently accept a singular header value', () {
      final email = Email(individualHeaders: {
        headerId: const TextHeaderValue('level:error code:virus Virus'),
      });

      expect(email.twpWarnings, isEmpty);
    });

    test('ignores non-text entries and nullable text values', () {
      final email = Email(individualHeaders: {
        headerId: const AllHeaderValue([
          TextHeaderValue(null),
          RawHeaderValue('level:error code:raw Raw'),
          TextHeaderValue('level:warn code:text Text'),
        ]),
      });

      expect(email.twpWarnings, hasLength(1));
      expect(email.twpWarnings.single.code, 'text');
    });
  });

  group('EmailExtension.twpWarnings with X-Suspicious-* headers', () {
    final twpHeaderId = IndividualHeaderIdentifier
        .asText(twpMessageHeaderName)
        .all();
    final displayNameId = IndividualHeaderIdentifier
        .asText(suspiciousDisplayNameHeaderName);
    final domainId = IndividualHeaderIdentifier
        .asText(suspiciousDomainHeaderName);

    test('adds one warn suspicious-sender warning after the X-TWP-Message ones', () {
      final email = Email(individualHeaders: {
        twpHeaderId: const AllHeaderValue([
          TextHeaderValue('level:error code:virus Virus'),
        ]),
        displayNameId: const TextHeaderValue(' TRUE '),
      });

      expect(email.twpWarnings, hasLength(2));
      expect(email.twpWarnings.last.code, suspiciousSenderTwpCode);
      expect(email.twpWarnings.last.level, TwpWarningLevel.warn);
      expect(email.twpWarnings.last.index, 1);
    });

    test('adds it from the domain header alone', () {
      final email = Email(individualHeaders: {
        domainId: const TextHeaderValue('true'),
      });

      expect(email.twpWarnings.single.code, suspiciousSenderTwpCode);
      expect(email.twpWarnings.single.index, 0);
    });

    test('does not add it when an X-TWP-Message header already has the code', () {
      final email = Email(individualHeaders: {
        twpHeaderId: const AllHeaderValue([
          TextHeaderValue('level:info code:Suspicious-Sender Check the sender'),
        ]),
        displayNameId: const TextHeaderValue('true'),
      });

      expect(email.twpWarnings, hasLength(1));
      expect(email.twpWarnings.single.level, TwpWarningLevel.info);
    });

    test('does not add it when the flags are not true', () {
      final email = Email(individualHeaders: {
        displayNameId: const TextHeaderValue('false'),
        domainId: const TextHeaderValue('yes'),
      });

      expect(email.twpWarnings, isEmpty);
    });

    test('keeps the warning once after a round trip through twpMessages', () {
      final email = Email(individualHeaders: {
        displayNameId: const TextHeaderValue('true'),
      });
      final restored = Email(individualHeaders: {
        twpHeaderId: AllHeaderValue.fromTexts(email.twpMessages),
        displayNameId: const TextHeaderValue('true'),
      });

      expect(restored.twpWarnings, email.twpWarnings);
    });
  });
}
