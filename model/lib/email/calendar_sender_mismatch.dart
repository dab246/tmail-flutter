import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

const calendarSenderMismatchHeaderName = 'X-Twake-Calendar-Sender-Mismatch';
const calendarSenderMismatchTwpCode = 'calendar-sender-mismatch';

/// The addresses behind the `calendar-sender-mismatch` warning, read from
/// `X-Twake-Calendar-Sender-Mismatch: organizer=<a@x>; sender=<b@y>`.
class CalendarSenderMismatch with EquatableMixin {
  static const _addressMaxLength = 320;
  static final _controlCharacters = RegExp(r'[\u0000-\u001f\u007f-\u009f]+');

  final String? organizer;
  final String? sender;

  const CalendarSenderMismatch({this.organizer, this.sender});

  /// Tolerant: parameters in any order, case-insensitive names, with or
  /// without `<…>`. The first value of a repeated parameter wins.
  factory CalendarSenderMismatch.parse(String? value) {
    final addresses = <String, String?>{};
    for (final parameter in (value ?? '').split(';')) {
      final separatorIndex = parameter.indexOf('=');
      if (separatorIndex < 0) continue;
      final name = parameter.substring(0, separatorIndex).trim().toLowerCase();
      addresses.putIfAbsent(
        name,
        () => _cleanAddress(parameter.substring(separatorIndex + 1)),
      );
    }
    return CalendarSenderMismatch(
      organizer: addresses['organizer'],
      sender: addresses['sender'],
    );
  }

  static String? _cleanAddress(String value) {
    var address = value.replaceAll(_controlCharacters, '').trim();
    if (address.startsWith('<')) address = address.substring(1);
    if (address.endsWith('>')) {
      address = address.substring(0, address.length - 1);
    }
    address = address.trim();
    if (address.isEmpty) return null;
    // The address comes from the server, so a huge one is cut for display.
    final characters = address.characters;
    return characters.length > _addressMaxLength
        ? '${characters.take(_addressMaxLength)}…'
        : address;
  }

  @override
  List<Object?> get props => [organizer, sender];
}
