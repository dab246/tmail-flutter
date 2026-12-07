import 'package:core/presentation/extensions/color_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jmap_dart_client/jmap/mail/email/email.dart';
import 'package:tmail_ui_user/features/email/presentation/providers/twp_warning_notifier.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

/// Replaces the sender avatar with a red warning badge while the email
/// carries a visible error-level server warning.
class TwpDangerAvatar extends ConsumerWidget {
  final EmailId? emailId;
  final double size;
  final EdgeInsetsGeometry? padding;
  final Widget child;

  const TwpDangerAvatar({
    super.key,
    required this.emailId,
    required this.size,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDangerous = ref.watch(twpWarningNotifierProvider.select((state) =>
        emailId != null && state.emailId == emailId && state.hasDangerWarning));
    if (!isDangerous) return child;

    final badge = Semantics(
      label: AppLocalizations.of(context).twpWarningDangerousMessage,
      image: true,
      child: Container(
        key: const Key('twp_danger_avatar_badge'),
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColor.colorErrorState,
          shape: BoxShape.circle,
        ),
        child: ExcludeSemantics(
          child: Icon(
            Icons.error_outline,
            color: Colors.white,
            size: size * 0.6,
          ),
        ),
      ),
    );
    return padding == null ? badge : Padding(padding: padding!, child: badge);
  }
}
