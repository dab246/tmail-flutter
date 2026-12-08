import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:model/model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'twp_warning_notifier.g.dart';

class TwpWarningState {
  final EmailId? emailId;
  final List<TwpWarning> warnings;
  final Set<String> dismissedKeywords;
  final CalendarSenderMismatch calendarSenderMismatch;

  const TwpWarningState({
    this.emailId,
    this.warnings = const [],
    this.dismissedKeywords = const {},
    this.calendarSenderMismatch = const CalendarSenderMismatch(),
  });

  List<TwpWarning> get visibleWarnings => warnings.where((warning) =>
      !dismissedKeywords.contains(
        KeyWordIdentifierExtension.twpWarningDismissed(warning).value,
      )).toList();

  bool get hasDangerWarning => visibleWarnings
      .any((warning) => warning.level == TwpWarningLevel.error);

  TwpWarningState copyWith({
    EmailId? emailId,
    List<TwpWarning>? warnings,
    Set<String>? dismissedKeywords,
  }) => TwpWarningState(
    emailId: emailId ?? this.emailId,
    warnings: warnings ?? this.warnings,
    dismissedKeywords: dismissedKeywords ?? this.dismissedKeywords,
    calendarSenderMismatch: calendarSenderMismatch,
  );
}

@Riverpod(name: 'twpWarningNotifierProvider')
class TwpWarningNotifier extends _$TwpWarningNotifier {
  EmailId? _dismissalEmailId;
  Set<String> _liveDismissedKeywords = const {};
  Set<String> _optimisticDismissedKeywords = const {};

  @override
  TwpWarningState build() => const TwpWarningState();

  void setWarnings(
    EmailId emailId,
    List<TwpWarning> warnings, {
    CalendarSenderMismatch calendarSenderMismatch =
        const CalendarSenderMismatch(),
  }) {
    if (_dismissalEmailId != emailId) {
      _liveDismissedKeywords = const {};
      _optimisticDismissedKeywords = const {};
    }
    _dismissalEmailId = emailId;
    state = TwpWarningState(
      emailId: emailId,
      warnings: List.unmodifiable(warnings),
      dismissedKeywords: _effectiveDismissedKeywords,
      calendarSenderMismatch: calendarSenderMismatch,
    );
  }

  void clearWarnings() {
    state = TwpWarningState(dismissedKeywords: state.dismissedKeywords);
  }

  void setKeywords(Map<KeyWordIdentifier, bool>? keywords) {
    final liveDismissedKeywords = keywords?.entries
        .where((entry) => entry.value &&
            entry.key.value.startsWith(twpWarningDismissedKeywordPrefix))
        .map((entry) => entry.key.value)
        .toSet() ?? <String>{};
    if (_hasSameValues(_liveDismissedKeywords, liveDismissedKeywords)) return;
    _liveDismissedKeywords = liveDismissedKeywords;
    state = state.copyWith(dismissedKeywords: _effectiveDismissedKeywords);
  }

  bool ownsWarningsFor(EmailId emailId) => _dismissalEmailId == emailId;

  void markDismissed(TwpWarning warning) {
    _optimisticDismissedKeywords = {
      ..._optimisticDismissedKeywords,
      KeyWordIdentifierExtension.twpWarningDismissed(warning).value,
    };
    state = state.copyWith(dismissedKeywords: _effectiveDismissedKeywords);
  }

  Set<String> get _effectiveDismissedKeywords => Set.unmodifiable({
    ..._liveDismissedKeywords,
    ..._optimisticDismissedKeywords,
  });

  bool _hasSameValues(Set<String> current, Set<String> next) =>
      current.length == next.length && current.containsAll(next);
}
