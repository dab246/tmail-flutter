import 'package:core/presentation/extensions/theme_colors_extension.dart';
import 'package:core/presentation/views/button/tmail_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../model/drive_intent_image_assets.dart';

/// Static, non-interactive placeholder shown over the Drive intent
/// webview/iframe while the real page is loading. Mirrors the Twake Drive
/// dialog's own loading-state design (flat grey blocks, no shimmer — the
/// reference design has none) rather than a generic spinner.
class DriveIntentSkeletonLoader extends StatelessWidget {
  final bool mobile;
  final DriveIntentImageAssets imageAssets;
  final TMailButtonWidget? closeButton;

  const DriveIntentSkeletonLoader.table({super.key, required this.imageAssets, this.closeButton})
      : mobile = false;
  const DriveIntentSkeletonLoader.list({super.key, required this.imageAssets, this.closeButton})
      : mobile = true;

  static const int _rowCount = 6;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.background.paper,
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      // Table layout has no close slot (#4738).
      child: mobile
          ? _buildMobile(context)
          : Stack(
              children: [
                Positioned.fill(child: _buildWeb(context)),
                if (closeButton != null)
                  Positioned(
                    top: 12,
                    right: 17,
                    child: closeButton!,
                  ),
              ],
            ),
    );
  }

  Widget _buildWeb(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                imageAssets.driveLogo,
                width: 169,
                height: 28,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _rect(context, width: 244, height: 32),
                  const Spacer(),
                  _searchBarPlaceholder(context),
                  const SizedBox(width: 16),
                  _rect(context, width: 30, height: 30, radius: 7),
                  const SizedBox(width: 8),
                  _rect(context, width: 30, height: 30, radius: 7),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _rect(context, width: 51, height: 16),
                  const SizedBox(width: 8),
                  _rect(context, width: 25, height: 16),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              children: [
                _tableHeaderRow(context),
                _divider(context),
                for (var i = 0; i < _rowCount; i++) ...[
                  _tableDataRow(context),
                  _divider(context),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tableHeaderRow(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Expanded(child: SizedBox(height: 48)),
            _tableHeaderCell(context, width: 83, height: 19),
            _tableHeaderCell(context, width: 30, height: 19),
          ],
        ),
      );

  Widget _tableHeaderCell(BuildContext context, {required double width, required double height}) =>
      SizedBox(
        width: 156,
        height: 48,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _rect(context, width: width, height: height),
          ),
        ),
      );

  Widget _tableDataRow(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    _rect(context, width: 20, height: 20, radius: 4),
                    const SizedBox(width: 12),
                    _rect(context, width: 124, height: 20),
                  ],
                ),
              ),
            ),
            _tableValueCell(context, width: 86, height: 20),
            _tableValueCell(context, width: 86, height: 20),
          ],
        ),
      );

  Widget _tableValueCell(BuildContext context, {required double width, required double height}) =>
      SizedBox(
        width: 156,
        height: 48,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _rect(context, width: width, height: height),
          ),
        ),
      );

  Widget _buildMobile(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SvgPicture.asset(
                  imageAssets.driveLogo,
                  alignment: Alignment.centerLeft,
                  width: 169,
                  height: 28,
                ),
              ),
              ?closeButton,
            ],
          ),
          const SizedBox(height: 16),
          _searchBarPlaceholder(context, fillWidth: true),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                children: [
                  for (var i = 0; i < _rowCount; i++) ...[
                    _cardRow(context),
                    if (i != _rowCount - 1) const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardRow(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _rect(context, width: 40, height: 40, radius: 10),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: _rect(context, height: 14),
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  widthFactor: 0.4,
                  child: _rect(context, height: 12),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _searchBarPlaceholder(BuildContext context, {bool fillWidth = false}) => Container(
        width: fillWidth ? null : 262,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: context.colors.background.defaultColor,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          children: [
            TMailButtonWidget.fromIcon(
              icon: imageAssets.searchIcon,
              iconColor: context.colors.text.primary.withValues(alpha: 0.4),
              backgroundColor: Colors.transparent,
              hoverColor: Colors.transparent,
              padding: const EdgeInsets.all(8),
            ),
          ],
        ),
      );

  Widget _divider(BuildContext context) => Container(height: 1, color: context.colors.divider);

  Widget _rect(BuildContext context, {
    double? width,
    required double height,
    double radius = 6,
  }) =>
      Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.colors.action.selected,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}
