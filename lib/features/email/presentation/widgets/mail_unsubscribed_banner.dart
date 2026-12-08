
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:flutter/material.dart';
import 'package:model/email/presentation_email.dart';
import 'package:tmail_ui_user/features/email/presentation/model/email_unsubscribe.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

class MailUnsubscribedBanner extends StatelessWidget {
  final PresentationEmail? presentationEmail;
  final EmailUnsubscribe? emailUnsubscribe;

  const MailUnsubscribedBanner({
    super.key,
    required this.presentationEmail,
    this.emailUnsubscribe
  });

  @override
  Widget build(BuildContext context) {
    if (presentationEmail?.isSubscribed == true && emailUnsubscribe == null) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 16, horizontal: 20),
        child: Text(
          AppLocalizations.of(context).mailUnsubscribedMessage(presentationEmail?.firstEmailAddressInFrom ?? ''),
          style: ThemeUtils.defaultTextStyleInterFont.copyWith(
            fontWeight: FontWeight.normal,
            fontSize: 15,
            color: context.colors.text.secondary
          ),
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }
}