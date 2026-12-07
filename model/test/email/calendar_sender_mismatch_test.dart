import 'package:flutter_test/flutter_test.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_header_value.dart';
import 'package:jmap_dart_client/jmap/mail/email/individual_header_identifier.dart';
import 'package:model/model.dart';

void main() {
  group('CalendarSenderMismatch.parse', () {
    for (final tc in [
      (
        description: 'reads organizer and sender without angle brackets',
        value: 'organizer=<boss@example.com>; sender=<intruder@example.org>',
      ),
      (
        description: 'accepts any order, any name case and bare addresses',
        value: ' SENDER = intruder@example.org ;Organizer=boss@example.com',
      ),
    ]) {
      test(tc.description, () {
        expect(
          CalendarSenderMismatch.parse(tc.value),
          const CalendarSenderMismatch(
            organizer: 'boss@example.com',
            sender: 'intruder@example.org',
          ),
        );
      });
    }

    test('leaves the organizer null when it is missing', () {
      expect(
        CalendarSenderMismatch.parse('sender=<intruder@example.org>'),
        const CalendarSenderMismatch(sender: 'intruder@example.org'),
      );
    });

    test('returns no address for a null, empty or malformed value', () {
      for (final value in [null, '', 'garbage', '; ;', 'sender=', 'sender=<>']) {
        expect(
          CalendarSenderMismatch.parse(value),
          const CalendarSenderMismatch(),
          reason: 'value: $value',
        );
      }
    });

    test('ignores unknown parameters', () {
      expect(
        CalendarSenderMismatch.parse(
          'attendee=<guest@example.com>; sender=<intruder@example.org>',
        ),
        const CalendarSenderMismatch(sender: 'intruder@example.org'),
      );
    });

    test('keeps the first value of a repeated parameter', () {
      expect(
        CalendarSenderMismatch.parse(
          'sender=<first@example.org>; sender=<second@example.org>',
        ),
        const CalendarSenderMismatch(sender: 'first@example.org'),
      );
    });

    test('drops control characters from an address', () {
      expect(
        CalendarSenderMismatch.parse('sender=<intru\u0000der@exa\u009fmple.org\n>'),
        const CalendarSenderMismatch(sender: 'intruder@example.org'),
      );
    });

    test('cuts an address longer than 320 characters', () {
      final longAddress = '${'a' * 400}@example.org';

      final sender = CalendarSenderMismatch.parse('sender=$longAddress').sender;

      expect(sender, '${'a' * 320}…');
    });

    test('keeps an address of exactly 320 characters', () {
      final address = 'a' * 320;

      expect(CalendarSenderMismatch.parse('sender=$address').sender, address);
    });

    test('parses a huge hostile value in linear time', () {
      final value = 'sender=<${'\u0001a' * 500000}>;' * 2;
      final stopwatch = Stopwatch()..start();

      CalendarSenderMismatch.parse(value);

      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
    });
  });

  group('EmailExtension.calendarSenderMismatch', () {
    test('parses the X-Twake-Calendar-Sender-Mismatch header', () {
      final email = Email(individualHeaders: {
        IndividualHeaderIdentifier.asText(calendarSenderMismatchHeaderName):
            const TextHeaderValue('organizer=<boss@example.com>; sender=<intruder@example.org>'),
      });

      expect(
        email.calendarSenderMismatch,
        const CalendarSenderMismatch(
          organizer: 'boss@example.com',
          sender: 'intruder@example.org',
        ),
      );
    });

    test('returns no address without the header', () {
      expect(Email().calendarSenderMismatch, const CalendarSenderMismatch());
    });
  });
}
