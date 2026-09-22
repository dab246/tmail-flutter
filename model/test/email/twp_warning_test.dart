import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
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

  test('deduplicates exact warning triplets and rebuilds contiguous indexes', () {
    final warnings = [
      TwpWarning.parse('level:error code:virus Virus found', 0),
      TwpWarning.parse('level:error code:virus Virus found', 1),
      TwpWarning.parse('level:warn code:virus Virus found', 2),
      TwpWarning.parse('level:error code:virus Different text', 3),
    ];

    final result = deduplicateTwpWarnings(warnings);

    expect(result, hasLength(3));
    expect(result.map((warning) => warning.index), [0, 1, 2]);
    expect(result[1].level, TwpWarningLevel.warn);
    expect(result[2].fallbackText, 'Different text');
  });

  group('EmailExtension.twpWarnings', () {
    final headerId = IndividualHeaderIdentifier
        .asText(twpMessageHeaderName)
        .all();

    test('parses and deduplicates an all-form individual header in order', () {
      final email = Email(individualHeaders: {
        headerId: const AllHeaderValue([
          TextHeaderValue('level:info code:one First'),
          TextHeaderValue('level:info code:one First'),
          TextHeaderValue('level:error code:two Second'),
        ]),
      });

      expect(email.twpWarnings, hasLength(2));
      expect(email.twpWarnings[0].code, 'one');
      expect(email.twpWarnings[1].code, 'two');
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
}
