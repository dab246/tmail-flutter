
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/extensions/color_extension.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/style_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/avatar/gradient_circle_avatar_icon.dart';
import 'package:core/utils/direction_utils.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:jmap_dart_client/jmap/mail/email/email_address.dart';
import 'package:model/extensions/email_address_extension.dart';
import 'package:tmail_ui_user/main/utils/app_utils.dart';

typedef DeleteContactCallbackAction = Function(EmailAddress contactDeleted);

class ContactInputTagItem extends StatelessWidget {

  final EmailAddress contact;
  final bool isTagFocused;
  final bool hasError;
  final bool isAvatarAlwaysShown;
  final DeleteContactCallbackAction? deleteContactCallbackAction;

  const ContactInputTagItem(
    this.contact,
    {
      Key? key,
      this.isTagFocused = false,
      this.hasError = false,
      this.isAvatarAlwaysShown = false,
      this.deleteContactCallbackAction
    }
  ) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final imagePaths = Get.find<ImagePaths>();

    final itemChild = Chip(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      avatar: isAvatarAlwaysShown || contact.displayName.isNotEmpty
        ? GradientCircleAvatarIcon(
            colors: contact.avatarColors,
            iconSize: 20,
            labelFontSize: 11,
            label: contact.labelAvatar)
        : null,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      padding: DirectionUtils.isDirectionRTLByHasAnyRtl(contact.asString())
        ? EdgeInsets.zero
        : const EdgeInsets.all(6),
      label: Text(
        contact.asString(),
        maxLines: 1,
        softWrap: CommonTextStyle.defaultSoftWrap,
        overflow: CommonTextStyle.defaultTextOverFlow,
        style: ThemeUtils.defaultTextStyleInterFont.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: context.colors.text.primary,
        ),
      ),
      deleteIcon: deleteContactCallbackAction != null
        ? SvgPicture.asset(
            imagePaths.icClose,
            width: 20,
            height: 20,
            colorFilter: context.colors.text.icon.asFilter(),
            fit: BoxFit.fill)
        : null,
      labelStyle: ThemeUtils.defaultTextStyleInterFont.copyWith(
        color: context.colors.text.primary,
        fontSize: 14,
        fontWeight: FontWeight.normal,
      ),
      backgroundColor: _getTagBackgroundColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: _getTagBorderSide(context)
      ),
      onDeleted: () => deleteContactCallbackAction?.call(contact),
    );

    if (PlatformInfo.isWeb) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: itemChild
      );
    } else {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: itemChild
      );
    }
  }

  bool get _isValid => !hasError && _isValidEmailAddress(contact.emailAddress);

  bool _isValidEmailAddress(String value) => value.isEmail || AppUtils.isEmailLocalhost(value);

  Color _getTagBackgroundColor(BuildContext context) {
    if (isTagFocused) {
      return context.colors.action.selected;
    } else {
      return _isValid
        ? context.colors.background.defaultColor
        : context.colors.background.paper;
    }
  }

  BorderSide _getTagBorderSide(BuildContext context) {
    if (isTagFocused) {
      return BorderSide(
      width: 1,
      color: context.colors.primary.main);
    } else {
      return BorderSide(
        width: _isValid ? 0 : 1,
        color: _isValid
          ? context.colors.background.defaultColor
          : context.colors.error.main
      );
    }
  }
}