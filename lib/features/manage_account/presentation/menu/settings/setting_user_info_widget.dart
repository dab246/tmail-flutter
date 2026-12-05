import 'package:core/presentation/resources/fixed_colors.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/dialog/confirm_dialog_button.dart';
import 'package:flutter/material.dart';
import 'package:model/extensions/oidc_user_info_extension.dart';
import 'package:model/oidc/response/oidc_user_info.dart';
import 'package:tmail_ui_user/features/base/widget/user_avatar_builder.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';
import 'package:tmail_ui_user/features/delegation/presentation/widgets/account_switcher_avatar.dart';

typedef OnOpenCommonSetting = void Function(OidcUserInfo oidcUserInfo);

class SettingUserInfoWidget extends StatelessWidget {
  final String ownEmailAddress;
  final String ownDisplayName;
  final OidcUserInfo? oidcUserInfo;
  final ImagePaths imagePaths;
  final OnOpenCommonSetting? onOpenCommonSetting;

  const SettingUserInfoWidget({
    Key? key,
    required this.ownEmailAddress,
    required this.imagePaths,
    this.ownDisplayName = '',
    this.oidcUserInfo,
    this.onOpenCommonSetting,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: context.colors.background.paper,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              UserAvatarBuilder(
                username: avatarLetterInitials(ownEmailAddress, ownDisplayName),
                size: 94,
                textStyle: ThemeUtils.textStyleInter500().copyWith(
                  fontSize: 50,
                  height: 80 / 50,
                  letterSpacing: 0.24,
                  color: FixedColors.onColored,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ownDisplayName.isNotEmpty)
                      Text(
                        ownDisplayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ThemeUtils.textStyleInter600().copyWith(
                          fontSize: 22,
                          height: 28 / 22,
                          color: context.colors.text.primary,
                        ),
                      ),
                    Text(
                      ownEmailAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeUtils.textStyleM3BodyMedium.copyWith(
                        color: context.colors.text.secondary.withValues(alpha: 0.48),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (oidcUserInfo?.isWorkplaceFqdnValid == true)
            Container(
              constraints: const BoxConstraints(minWidth: 253),
              height: 40,
              margin: const EdgeInsetsDirectional.only(top: 16),
              child: ConfirmDialogButton(
                label: AppLocalizations.of(context).manageYourTwakeAccount,
                backgroundColor: context.colors.background.paper,
                textColor: context.colors.primary.main,
                borderColor: context.colors.primary.main,
                icon: imagePaths.icUser,
                iconSize: 18,
                onTapAction: () => onOpenCommonSetting?.call(oidcUserInfo!),
              ),
            )
        ],
      ),
    );
  }
}
