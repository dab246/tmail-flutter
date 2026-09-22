import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:jmap_dart_client/jmap/mail/email/keyword_identifier.dart';
import 'package:model/model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'twp_warning_notifier.g.dart';

const _twpWarningDismissedKeywordPrefix = 'twp-warning-dismissed-';

class TwpWarningState {
  final EmailId? emailId;
  final List<TwpWarning> warnings;
  final Set<String> dismissedKeywords;

  const TwpWarningState({
    this.emailId,
    this.warnings = const [],
    this.dismissedKeywords = const {},
  });

  TwpWarningState copyWith({
    EmailId? emailId,
    List<TwpWarning>? warnings,
    Set<String>? dismissedKeywords,
  }) => TwpWarningState(
    emailId: emailId ?? this.emailId,
    warnings: warnings ?? this.warnings,
    dismissedKeywords: dismissedKeywords ?? this.dismissedKeywords,
  );
}

@Riverpod(name: 'twpWarningNotifierProvider')
class TwpWarningNotifier extends _$TwpWarningNotifier {
  @override
  TwpWarningState build() => const TwpWarningState();

  void setWarnings(EmailId emailId, List<TwpWarning> warnings) {
    state = TwpWarningState(
      emailId: emailId,
      warnings: List.unmodifiable(warnings),
      dismissedKeywords: state.dismissedKeywords,
    );
  }

  void clearWarnings() {
    state = TwpWarningState(dismissedKeywords: state.dismissedKeywords);
  }

  void setKeywords(Map<KeyWordIdentifier, bool>? keywords) {
    final dismissedKeywords = keywords?.entries
        .where((entry) => entry.value &&
            entry.key.value.startsWith(_twpWarningDismissedKeywordPrefix))
        .map((entry) => entry.key.value)
        .toSet() ?? <String>{};
    if (_hasSameValues(state.dismissedKeywords, dismissedKeywords)) return;
    state = state.copyWith(dismissedKeywords: dismissedKeywords);
  }

  bool _hasSameValues(Set<String> current, Set<String> next) =>
      current.length == next.length && current.containsAll(next);
}
