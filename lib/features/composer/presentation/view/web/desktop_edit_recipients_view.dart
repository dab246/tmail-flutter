import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/extensions/string_extension.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/button/tmail_button_widget.dart';
import 'package:core/presentation/views/dialog/confirm_dialog_button.dart';
import 'package:flutter/material.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_address.dart';
import 'package:model/extensions/email_address_extension.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:tmail_ui_user/features/base/widget/email_address_with_copy_widget.dart';
import 'package:tmail_ui_user/features/base/widget/user_avatar_builder.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

class DesktopEditRecipientsView extends StatelessWidget {
  final EmailAddress emailAddress;
  final ImagePaths imagePaths;
  final double width;
  final VoidCallback onCopyAction;
  final VoidCallback onEditAction;
  /// Null hides the create-rule button.
  final VoidCallback? onCreateRuleAction;
  final VoidCallback onCloseAction;

  const DesktopEditRecipientsView({
    super.key,
    required this.emailAddress,
    required this.imagePaths,
    required this.width,
    required this.onCopyAction,
    required this.onEditAction,
    this.onCreateRuleAction,
    required this.onCloseAction,
  });

  @override
  Widget build(BuildContext context) {
    return PointerInterceptor(
      child: Container(
        width: width,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          color: context.colors.background.paper,
          boxShadow: [
            BoxShadow(
              color: FixedColors.shadow.withValues(alpha: 0.15),
              blurRadius: 8,
              spreadRadius: 3,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: FixedColors.shadow.withValues(alpha: 0.3),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                top: 36,
                bottom: 12,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      UserAvatarBuilder(
                        username: emailAddress.asString().firstLetterToUpperCase,
                        size: 42,
                        textStyle: ThemeUtils.textStyleInter600().copyWith(
                          fontSize: 16,
                          height: 22 / 16,
                          letterSpacing: -0.41,
                          color: context.colors.background.paper,
                        ),
                        padding: const EdgeInsetsDirectional.only(end: 16),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (emailAddress.displayName.isNotEmpty)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(end: 24),
                                child: Text(
                                  emailAddress.displayName,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: context.colors.text.primary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            EmailAddressWithCopyWidget(
                              label: emailAddress.emailAddress,
                              copyLabelIcon: imagePaths.icCopy,
                              textStyle: ThemeUtils.textStyleBodyBody2(
                                color: context.colors.text.secondary,
                              ),
                              copyIconMargin: const EdgeInsetsDirectional.only(
                                start: 7,
                              ),
                              copyIconColor: context.colors.text.secondary,
                              onCopyButtonAction: onCopyAction,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 127),
                          margin: const EdgeInsetsDirectional.only(end: 8),
                          height: 36,
                          child: ConfirmDialogButton(
                            label: AppLocalizations.of(context).editEmail,
                            backgroundColor: context.colors.primary.main,
                            textColor: context.colors.primary.contrastText,
                            onTapAction: onEditAction,
                          ),
                        ),
                      ),
                      if (onCreateRuleAction != null)
                        Flexible(
                          child: Container(
                            constraints: const BoxConstraints(minWidth: 134),
                            height: 36,
                            child: ConfirmDialogButton(
                              label: AppLocalizations.of(context).createARule,
                              backgroundColor: context.colors.background.paper,
                              textColor: context.colors.primary.main,
                              borderColor: context.colors.primary.main,
                              onTapAction: onCreateRuleAction,
                            ),
                          ),
                        ),
                    ],
                  )
                ],
              ),
            ),
            PositionedDirectional(
              top: 0,
              end: 0,
              child: TMailButtonWidget.fromIcon(
                icon: imagePaths.icCloseDialog,
                iconSize: 24,
                iconColor: context.colors.text.secondary,
                padding: const EdgeInsets.all(10),
                borderRadius: 24,
                backgroundColor: Colors.transparent,
                onTapActionCallback: onCloseAction,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
