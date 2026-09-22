import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:model/model.dart';
import 'package:tmail_ui_user/features/email/presentation/providers/twp_warning_notifier.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';
import 'package:tmail_ui_user/main/localizations/twp_warning_code_resolver.dart';

class TwpWarningBanner extends ConsumerWidget {
  const TwpWarningBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final warnings = ref.watch(
      twpWarningNotifierProvider.select((state) => state.warnings),
    );
    if (warnings.isEmpty) return const SizedBox.shrink();

    final localizations = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: warnings.map((warning) => Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        child: LinagoraAlert(
          key: Key('twp_warning_banner_${warning.index}'),
          message: TwpWarningCodeResolver.resolveMessage(
            warning,
            localizations,
          ),
          color: warning.level.alertColor,
          size: LinagoraAlertSize.compact,
        ),
      )).toList(),
    );
  }
}

extension on TwpWarningLevel {
  LinagoraAlertColor get alertColor => switch (this) {
    TwpWarningLevel.info => LinagoraAlertColor.primary,
    TwpWarningLevel.warn => LinagoraAlertColor.warning,
    TwpWarningLevel.error => LinagoraAlertColor.error,
  };
}
