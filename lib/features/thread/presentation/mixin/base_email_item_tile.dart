import 'package:core/presentation/resources/fixed_colors.dart';

import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/extensions/color_extension.dart';
import 'package:core/presentation/resources/image_paths.dart';
import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/utils/style_utils.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/text/rich_text_builder.dart';
import 'package:core/presentation/views/text/text_overflow_builder.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:model/email/email_action_type.dart';
import 'package:model/email/presentation_email.dart';
import 'package:model/extensions/presentation_email_extension.dart';
import 'package:model/extensions/presentation_mailbox_extension.dart';
import 'package:model/mailbox/presentation_mailbox.dart';
import 'package:tmail_ui_user/features/base/model/ui_keys.dart';
import 'package:tmail_ui_user/features/mailbox/presentation/extensions/presentation_mailbox_extension.dart';
import 'package:tmail_ui_user/features/thread/domain/model/search_query.dart';
import 'package:tmail_ui_user/features/thread/presentation/styles/item_email_tile_styles.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

typedef OnPressEmailActionClick = void Function(EmailActionType, PresentationEmail);
typedef OnMoreActionClick = Future<void> Function(PresentationEmail, RelativeRect?);

mixin BaseEmailItemTile {

  ResponsiveUtils get responsiveUtils;

  ImagePaths get imagePaths;

  Widget buildMailboxContain(
    BuildContext context,
    bool showMailboxLabel,
    PresentationEmail email
  ) {
    if (hasMailboxLabel(showMailboxLabel, email)) {
      return Container(
          margin: const EdgeInsetsDirectional.only(start: 8),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
          constraints: const BoxConstraints(maxWidth: 100),
          decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(100)),
              color: context.colors.action.selected),
          child: TextOverflowBuilder(
            email.mailboxContain?.getDisplayName(context) ?? '',
            style: ThemeUtils.defaultTextStyleInterFont.copyWith(
              fontSize: 10,
              color: context.colors.text.primary,
              height: 24 / 10,
              fontWeight: FontWeight.w500,
            ),
          )
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  bool isSearchEnabled(bool isSearchEmailRunning, SearchQuery? query) {
    return isSearchEmailRunning && query?.value.isNotEmpty == true;
  }

  FontWeight buildFontForReadEmail(PresentationEmail email) =>
      !email.hasRead ? FontWeight.w600 : FontWeight.normal;

  Color buildTextColorForReadEmail(BuildContext context, PresentationEmail email) =>
      email.hasRead ? context.colors.text.secondary : context.colors.text.primary;

  bool hasMailboxLabel(bool showMailboxLabel, PresentationEmail email) {
    return showMailboxLabel && email.mailboxContain != null;
  }

  String informationSender(PresentationEmail email, PresentationMailbox? mailbox) {
    if (mailbox?.isOutgoingMailbox == true) {
      return email.recipientsName();
    } else {
      return email.getSenderName();
    }
  }

  Widget buildInformationSender(
    BuildContext context,
    PresentationEmail email,
    PresentationMailbox? mailbox,
    bool isSearchEmailRunning,
    SearchQuery? query
  ) {
    if (isSearchEnabled(isSearchEmailRunning, query)) {
      return RichTextBuilder(
        textOrigin: informationSender(email, mailbox),
        wordToStyle: query?.value ?? '',
        styleOrigin: !email.hasRead
          ? ThemeUtils.textStyleBodyContact(color: context.colors.text.primary)
          : ThemeUtils.textStyleBodyBody2(color: context.colors.text.secondary),
        styleWord: !email.hasRead
          ? ThemeUtils.textStyleBodyContact(
              color: FixedColors.onSearchHighlight,
              backgroundColor: FixedColors.searchHighlight,
            )
          : ThemeUtils.textStyleBodyBody2(
              color: FixedColors.onSearchHighlight,
              backgroundColor: FixedColors.searchHighlight,
            ),
      );
    } else {
      return TextOverflowBuilder(
        informationSender(email, mailbox),
        style: !email.hasRead
          ? ThemeUtils.textStyleBodyContact(color: context.colors.text.primary)
          : ThemeUtils.textStyleBodyBody2(color: context.colors.text.secondary)
      );
    }
  }

  Widget buildEmailTitle(
    BuildContext context,
    PresentationEmail email,
    bool isSearchEmailRunning,
    SearchQuery? query
  ) {
    if (isSearchEnabled(isSearchEmailRunning, query)) {
      return RichTextBuilder(
        textOrigin: email.getEmailTitle(),
        wordToStyle: query?.value ?? '',
        preMarkedText: email.sanitizedSearchSnippetSubject,
        ensureHighlightVisible: true,
        styleOrigin: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: buildTextColorForReadEmail(context, email),
          fontWeight: buildFontForReadEmail(email),
        ),
        styleWord: Theme.of(context).textTheme.bodySmall?.copyWith(
          backgroundColor: FixedColors.searchHighlight,
          color: FixedColors.onSearchHighlight,
          fontWeight: buildFontForReadEmail(email),
        ),
      );
    } else {
      return TextOverflowBuilder(
        email.getEmailTitle(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: buildTextColorForReadEmail(context, email),
          fontWeight: buildFontForReadEmail(email),
        ),
      );
    }
  }

  Widget buildEmailPartialContent(
    BuildContext context,
    PresentationEmail email,
    bool isSearchEmailRunning,
    SearchQuery? query
  ) {
    if (isSearchEnabled(isSearchEmailRunning, query)) {
      return RichTextBuilder(
        textOrigin: email.getPartialContent(),
        wordToStyle: query?.value ?? '',
        preMarkedText: email.sanitizedSearchSnippetPreview,
        ensureHighlightVisible: true,
        styleOrigin: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: context.colors.text.secondary,
        ),
        styleWord: Theme.of(context).textTheme.bodySmall?.copyWith(
          backgroundColor: FixedColors.searchHighlight,
          color: FixedColors.onSearchHighlight,
        ),
      );
    } else {
      return TextOverflowBuilder(
        email.getPartialContent(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: context.colors.text.secondary,
        )
      );
    }
  }

  Widget buildDateTime(BuildContext context, PresentationEmail email) {
    return Text(
        email.getReceivedAt(Localizations.localeOf(context).toLanguageTag()),
        maxLines: 1,
        softWrap: CommonTextStyle.defaultSoftWrap,
        overflow: CommonTextStyle.defaultTextOverFlow,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: buildTextColorForReadEmail(context, email),
          fontWeight: buildFontForReadEmail(email),
        ),
    );
  }

  Widget buildIconChevron(BuildContext context) {
    return SvgPicture.asset(
        imagePaths.icChevron,
        colorFilter: context.colors.text.icon.asFilter(),
        width: 16,
        height: 16,
        fit: BoxFit.fill);
  }

  Widget buildIconAttachment(BuildContext context) {
    return SvgPicture.asset(
        imagePaths.icAttachment,
        width: 16,
        height: 16,
        colorFilter: ItemEmailTileStyles.actionIconColor(context).asFilter(),
        fit: BoxFit.fill);
  }

  Widget buildIconUnreadStatus() {
    return SvgPicture.asset(
      key: const Key(UiKeys.unreadStatusIcon),
      imagePaths.icUnreadStatus,
      width: 9,
      height: 9,
      fit: BoxFit.fill,
    );
  }

  Widget buildIconStar() {
    return SvgPicture.asset(
        imagePaths.icStar,
        width: 15,
        height: 15,
        fit: BoxFit.fill);
  }

  Widget buildIconAvatarText(BuildContext context, 
    PresentationEmail email,
    {
      double? iconSize,
      TextStyle? textStyle
    }
  ) {
    return Container(
      width: iconSize ?? ItemEmailTileStyles.avatarIconSize,
      height: iconSize ?? ItemEmailTileStyles.avatarIconSize,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: const CircleBorder(),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 1.0],
          colors: email.avatarColors
        )
      ),
      child: Text(
        email.getAvatarText(),
        style: textStyle ?? ThemeUtils.textStyleHeadingHeadingSmall(
          color: FixedColors.onColored,
        ),
      )
    );
  }

  Widget buildIconAvatarSelection(
      BuildContext context,
      PresentationEmail email,
      {
        double? iconSize,
        TextStyle? textStyle
      }
  ) {
    if (PlatformInfo.isWeb) {
      return Container(
        color: Colors.transparent,
        width: iconSize ?? 48,
        height: iconSize ?? 48,
        alignment: Alignment.center,
        padding: responsiveUtils.isDesktop(context)
            ? const EdgeInsetsDirectional.symmetric(horizontal: 4)
            : const EdgeInsetsDirectional.all(12),
        child: SvgPicture.asset(
            email.isSelected
                ? imagePaths.icSelected
                : imagePaths.icUnSelected,
            fit: BoxFit.fill),
      );
    } else {
      return Container(
          alignment: Alignment.center,
          color: Colors.transparent,
          child: SvgPicture.asset(
              email.isSelected
                  ? imagePaths.icSelected
                  : imagePaths.icUnSelected,
              width: 24, height: 24));
    }
  }

  Widget buildIconAnsweredOrForwarded(BuildContext context, {
    required PresentationEmail presentationEmail,
    double? width,
    double? height
  }) {
    if (presentationEmail.isAnsweredAndForwarded) {
      return _iconAnsweredOrForwardedWidget(context,
        iconPath:  imagePaths.icReplyAndForward,
        width: width,
        height: height
      );
    } else if (presentationEmail.isAnswered) {
      return _iconAnsweredOrForwardedWidget(context,
        iconPath: imagePaths.icReply,
        width: width,
        height: height
      );
    } else if (presentationEmail.isForwarded) {
      return _iconAnsweredOrForwardedWidget(context,
        iconPath: imagePaths.icForwarded,
        width: width,
        height: height
      );
    } else {
      return const SizedBox(width: 16, height: 16);
    }
  }

  Widget _iconAnsweredOrForwardedWidget(BuildContext context, {
    required String iconPath,
    double? width,
    double? height
  }) {
    return SvgPicture.asset(
      iconPath,
      width: width ?? 20,
      height: height ?? 20,
      colorFilter: ItemEmailTileStyles.actionIconColor(context).asFilter(),
      fit: BoxFit.fill);
  }

  String? messageToolTipForAnsweredOrForwarded(BuildContext context, PresentationEmail presentationEmail) {
    if (presentationEmail.isAnsweredAndForwarded) {
      return AppLocalizations.of(context).repliedAndForwardedMessage;
    } else if (presentationEmail.isAnswered) {
      return AppLocalizations.of(context).repliedMessage;
    } else if (presentationEmail.isForwarded){
      return AppLocalizations.of(context).forwardedMessage;
    } else {
      return null;
    }
  }

  Widget buildCalendarEventIcon({
    required BuildContext context,
    required PresentationEmail presentationEmail
  }) {
    return Padding(
      padding: ItemEmailTileStyles.getSpaceCalendarEventIcon(context, responsiveUtils),
      child: SvgPicture.asset(
        imagePaths.icCalendarEvent,
        width: 20,
        height: 20,
        fit: BoxFit.fill,
        colorFilter: presentationEmail.hasRead
          ? ItemEmailTileStyles.actionIconColor(context).asFilter()
          : context.colors.text.primary.asFilter(),
      ),
    );
  }

  Widget buildMarkAsImportantIcon(BuildContext context) {
    return Padding(
      key: const Key('important_flag_icon'),
      padding: ItemEmailTileStyles.getSpaceCalendarEventIcon(
        context,
        responsiveUtils,
      ),
      child: SvgPicture.asset(
        imagePaths.icMarkAsImportant,
        width: 20,
        height: 20,
        fit: BoxFit.fill,
        colorFilter: ItemEmailTileStyles.actionIconColor(context).asFilter(),
      ),
    );
  }
}
