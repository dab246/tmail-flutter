import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/presentation/providers/twp_warning_notifier.dart';

typedef DismissTwpWarningAction = Future<bool> Function(
  EmailId emailId,
  TwpWarning warning,
);

class TwpWarningStateBridge extends ConsumerStatefulWidget {
  final Email? contentEmail;
  final PresentationEmail? currentEmail;
  final Widget child;
  final DismissTwpWarningAction? onDismiss;

  const TwpWarningStateBridge({
    super.key,
    required this.contentEmail,
    required this.currentEmail,
    required this.child,
    this.onDismiss,
  });

  @override
  ConsumerState<TwpWarningStateBridge> createState() =>
      _TwpWarningStateBridgeState();
}

class _TwpWarningStateBridgeState
    extends ConsumerState<TwpWarningStateBridge> {
  bool _synchronizationScheduled = false;
  bool _warningsSynchronizationPending = false;
  bool _keywordsSynchronizationPending = false;

  @override
  void initState() {
    super.initState();
    _scheduleSynchronization(warnings: true, keywords: true);
  }

  @override
  void didUpdateWidget(TwpWarningStateBridge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleSynchronization(
      warnings: oldWidget.contentEmail != widget.contentEmail,
      keywords: oldWidget.currentEmail != widget.currentEmail,
    );
  }

  void _scheduleSynchronization({
    required bool warnings,
    required bool keywords,
  }) {
    _warningsSynchronizationPending |= warnings;
    _keywordsSynchronizationPending |= keywords;
    if (_synchronizationScheduled ||
        (!_warningsSynchronizationPending &&
            !_keywordsSynchronizationPending)) {
      return;
    }
    _synchronizationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final synchronizeWarnings = _warningsSynchronizationPending;
      final synchronizeKeywords = _keywordsSynchronizationPending;
      _synchronizationScheduled = false;
      _warningsSynchronizationPending = false;
      _keywordsSynchronizationPending = false;
      final notifier = ref.read(twpWarningNotifierProvider.notifier);
      if (synchronizeWarnings) {
        final contentEmail = widget.contentEmail;
        final emailId = contentEmail?.id;
        if (contentEmail != null && emailId != null) {
          notifier.setWarnings(
            emailId,
            contentEmail.twpWarnings,
            calendarSenderMismatch: contentEmail.calendarSenderMismatch,
          );
        } else {
          notifier.clearWarnings();
        }
      }
      if (synchronizeWarnings || synchronizeKeywords) {
        final contentEmailId = widget.contentEmail?.id;
        final currentEmail = widget.currentEmail;
        if (contentEmailId != null && currentEmail?.id == contentEmailId) {
          notifier.setKeywords(currentEmail?.keywords);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.onDismiss == null
      ? widget.child
      : TwpWarningDismissScope(onDismiss: _dismiss, child: widget.child);

  Future<void> _dismiss(EmailId emailId, TwpWarning warning) async {
    final onDismiss = widget.onDismiss;
    if (onDismiss == null) return;
    final dismissed = await onDismiss(emailId, warning);
    if (!mounted || !dismissed) return;
    final notifier = ref.read(twpWarningNotifierProvider.notifier);
    if (!notifier.ownsWarningsFor(emailId)) return;
    notifier.markDismissed(warning);
  }
}

class TwpWarningDismissScope extends InheritedWidget {
  final Future<void> Function(EmailId emailId, TwpWarning warning) onDismiss;

  const TwpWarningDismissScope({
    super.key,
    required this.onDismiss,
    required super.child,
  });

  static TwpWarningDismissScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TwpWarningDismissScope>();

  @override
  bool updateShouldNotify(TwpWarningDismissScope oldWidget) =>
      onDismiss != oldWidget.onDismiss;
}
