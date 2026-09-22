import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/presentation/providers/twp_warning_notifier.dart';

class TwpWarningStateBridge extends ConsumerStatefulWidget {
  final Email? contentEmail;
  final PresentationEmail? currentEmail;
  final Widget child;

  const TwpWarningStateBridge({
    super.key,
    required this.contentEmail,
    required this.currentEmail,
    required this.child,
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
          notifier.setWarnings(emailId, contentEmail.twpWarnings);
        } else {
          notifier.clearWarnings();
        }
      }
      if (synchronizeKeywords) {
        notifier.setKeywords(widget.currentEmail?.keywords);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
