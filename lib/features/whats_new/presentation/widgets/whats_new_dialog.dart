import 'dart:typed_data';

import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:flutter/material.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

typedef OnOpenReleaseNotesLink = void Function(String url);

/// The release notes of the running build under an optional banner: `- `
/// lines as bullets, others as paragraphs. Everything but the action scrolls,
/// so the action stays visible on a short screen.
class WhatsNewDialog extends StatelessWidget {
  static const Key releaseNotesLinkKey = ValueKey('whats_new_release_notes_link');
  static const Key bannerKey = ValueKey('whats_new_banner');
  static const Key gotItKey = ValueKey('whats_new_got_it');
  static const double _bannerHeight = 130;
  static const double _compactBannerHeight = 100;
  static const EdgeInsetsGeometry _insetPadding = EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 24);

  final String notes;
  final Uint8List? banner;
  final String? releaseNotesUrl;
  final VoidCallback onDismiss;
  final OnOpenReleaseNotesLink onOpenReleaseNotesLink;

  const WhatsNewDialog({
    super.key,
    required this.notes,
    required this.onDismiss,
    required this.onOpenReleaseNotesLink,
    this.banner,
    this.releaseNotesUrl,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context);
    final isPhone = MediaQuery.sizeOf(context).shortestSide < ResponsiveUtils.minTabletWidth;
    final style = _dialogStyle(context, isPhone);
    final radius = BorderRadius.circular(style.surfaceRadius);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      label: appLocalizations.whatsNewInTwakeMail,
      explicitChildNodes: true,
      child: Center(
        child: Padding(
          padding: _insetPadding,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: style.maxWidth),
            child: Material(
              type: MaterialType.transparency,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: style.surfaceColor,
                  borderRadius: radius,
                  boxShadow: style.surfaceShadow,
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Flexible(child: _buildScrollableBody(appLocalizations, style, isPhone)),
                      Padding(
                        padding: style.fixedFooterPadding,
                        child: Center(child: _buildGotItButton(appLocalizations, style)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  LinagoraDialogStyle _dialogStyle(BuildContext context, bool isPhone) {
    final material = LinagoraDialogStyle.material();
    // The action has a fixed height, so it grows with the system text size to keep its label whole.
    final style = material.copyWith(
      actionHeight: MediaQuery.textScalerOf(context).scale(material.actionHeight),
    );
    if (!isPhone) return style;
    return style.copyWith(
      headerPadding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 8),
      contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 16),
      fixedFooterPadding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 12),
    );
  }

  Widget _buildScrollableBody(AppLocalizations appLocalizations, LinagoraDialogStyle style, bool isPhone) {
    final banner = this.banner;
    final releaseNotesUrl = this.releaseNotesUrl;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (banner != null) _buildBanner(banner, style, isPhone),
          Padding(
            padding: style.headerPadding.add(const EdgeInsets.only(top: 16)),
            child: Semantics(
              header: true,
              child: Text(
                appLocalizations.whatsNewInTwakeMail,
                style: style.titleTextStyle,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Padding(
            padding: style.contentPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final line in _nonEmptyLines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildLine(line, style.messageTextStyle),
                  ),
                if (releaseNotesUrl != null)
                  Center(
                    child: TextButton(
                      key: releaseNotesLinkKey,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        foregroundColor: style.primaryActionColor,
                        textStyle: style.messageTextStyle,
                      ),
                      onPressed: () => onOpenReleaseNotesLink(releaseNotesUrl),
                      child: Text(appLocalizations.seeEverythingThatsNew, textAlign: TextAlign.center),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A tinted strip showing the top of the illustration, its bottom cut as in the web app.
  Widget _buildBanner(Uint8List banner, LinagoraDialogStyle style, bool isPhone) {
    final height = isPhone ? _compactBannerHeight : _bannerHeight;
    return ExcludeSemantics(
      child: Container(
        key: bannerKey,
        height: height,
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: 6),
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(color: style.primaryActionColor.withValues(alpha: 0.12)),
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: height * 1.2,
          child: Image.memory(banner, height: height * 1.2, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Widget _buildGotItButton(AppLocalizations appLocalizations, LinagoraDialogStyle style) {
    return LinagoraButton(
      buttonKey: gotItKey,
      label: appLocalizations.got_it,
      onPressed: onDismiss,
      variant: LinagoraButtonVariant.filled,
      height: style.actionHeight,
      padding: style.actionPadding,
      textStyle: style.actionTextStyle,
      backgroundColor: style.primaryActionColor,
      foregroundColor: style.onActionColor,
      hoverBackgroundColor: style.primaryActionHoverColor,
    );
  }

  Iterable<String> get _nonEmptyLines =>
      notes.split('\n').map((line) => line.trimRight()).where((line) => line.trim().isNotEmpty);

  Widget _buildLine(String line, TextStyle textStyle) {
    if (!line.startsWith('- ')) {
      return Text(line, style: textStyle);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('•', style: textStyle),
        const SizedBox(width: 8),
        Expanded(child: Text(line.substring(2), style: textStyle)),
      ],
    );
  }
}
