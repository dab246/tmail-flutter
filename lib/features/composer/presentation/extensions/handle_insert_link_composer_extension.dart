import 'package:core/presentation/extensions/color_extension.dart';
import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/utils/theme_utils.dart';
import 'package:core/presentation/views/button/tmail_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:tmail_ui_user/features/composer/presentation/composer_controller.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

extension HandleInsertLinkComposerExtension on ComposerController {
  void openInsertLink() {
    richTextWebController?.openInsertLink();
  }

  LinkOverlayOptions createLinkOverlayOptions(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context);
    return LinkOverlayOptions(
      tooltipOptions: LinkTooltipOverlayOptions(
        linkPrefixLabel: '${appLocalizations.goTo}:',
        editLinkLabel: appLocalizations.change,
        removeLinkTooltipMessage: appLocalizations.removeLink,
        backgroundColor: context.colors.background.paper,
        borderColor: context.colors.divider,
        linkPrefixLabelStyle: ThemeUtils.textStyleBodyBody3(
          color: context.colors.text.primary,
        ),
        linkLabelStyle: ThemeUtils.textStyleBodyBody3(
          color: context.colors.primary.main,
        ),
        editLinkLabelStyle: ThemeUtils.textStyleBodyBody3(
          color: context.colors.primary.main,
        ),
        removeLinkButtonBuilder: (_, onTap) => TMailButtonWidget.fromIcon(
          icon: imagePaths.icRemoveLink,
          iconSize: 20,
          iconColor: context.colors.primary.main,
          backgroundColor: Colors.transparent,
          onTapActionCallback: onTap,
        ),
      ),
      editDialogOptions: LinkEditDialogOverlayOptions(
        hintText: appLocalizations.text,
        hintUrl: appLocalizations.typeOrPasteLink,
        applyButtonLabel: appLocalizations.apply,
        rejectedUrlErrorText: appLocalizations.linkTypeNotAllowed,
        hintTextStyle: ThemeUtils.textStyleBodyBody3(
          color: context.colors.text.secondary,
        ),
        inputTextStyle: ThemeUtils.textStyleBodyBody3(
          color: context.colors.text.primary,
        ),
        applyButtonTextStyle: (isEnabled) => ThemeUtils.textStyleM3LabelLarge(
          color: isEnabled ? context.colors.primary.main : context.colors.border.main,
        ),
        textPrefixIcon: SvgPicture.asset(
          imagePaths.icText,
          colorFilter: context.colors.text.icon.asFilter(),
          width: 24,
          height: 24,
          fit: BoxFit.fill,
        ),
        urlPrefixIcon: SvgPicture.asset(
          imagePaths.icInsertLink,
          colorFilter: context.colors.text.icon.asFilter(),
          width: 24,
          height: 24,
          fit: BoxFit.fill,
        ),
        backgroundColor: context.colors.background.paper,
        inputBackgroundColor: context.colors.background.paper,
        dialogPadding: const EdgeInsetsDirectional.only(
          start: 16,
          end: 12,
          top: 16,
          bottom: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(
            width: 1,
            color: context.colors.divider,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(
            width: 1,
            color: context.colors.primary.main,
          ),
        ),
      ),
    );
  }
}
