import 'package:model/model.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

class TwpWarningCodeResolver {
  TwpWarningCodeResolver._();

  static final Map<String, String Function(AppLocalizations)> _registry = {
    'suspicious-sender': (localizations) =>
        localizations.twpWarningSuspiciousSender,
    'virus': (localizations) => localizations.twpWarningVirus,
    'virus-removed': (localizations) => localizations.twpWarningVirusRemoved,
  };

  static String resolveMessage(
    TwpWarning warning,
    AppLocalizations localizations, {
    CalendarSenderMismatch calendarSenderMismatch =
        const CalendarSenderMismatch(),
  }) {
    final code = warning.code.toLowerCase();
    if (code == calendarSenderMismatchTwpCode) {
      return _calendarSenderMismatchMessage(
        calendarSenderMismatch,
        localizations,
      );
    }
    return _registry[code]?.call(localizations) ?? warning.fallbackText;
  }

  static String _calendarSenderMismatchMessage(
    CalendarSenderMismatch mismatch,
    AppLocalizations localizations,
  ) {
    final sender = mismatch.sender;
    final organizer = mismatch.organizer;
    if (sender == null) {
      return localizations.twpWarningCalendarSenderMismatchUnknown;
    }
    if (organizer == null) {
      return localizations.twpWarningCalendarSenderMismatchNoOrganizer(sender);
    }
    return localizations.twpWarningCalendarSenderMismatch(organizer, sender);
  }
}
