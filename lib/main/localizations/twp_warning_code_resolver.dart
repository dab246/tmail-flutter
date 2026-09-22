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
    AppLocalizations localizations,
  ) => _registry[warning.code.toLowerCase()]?.call(localizations) ?? warning.fallbackText;
}
