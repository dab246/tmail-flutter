import 'package:core/presentation/utils/responsive_utils.dart';
import 'package:core/presentation/views/loading/skeleton_shimmer.dart';
import 'package:core/utils/platform_info.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/features/thread/presentation/styles/item_email_tile_styles.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

/// The rows of the email list while its first page loads.
class EmailListSkeleton extends StatelessWidget {
  /// Width factors of the lines of each row: the texts are not all as long.
  static const List<double> _lineWidthFactors = [0.48, 0.62, 0.40, 0.55, 0.44, 0.58, 0.36, 0.52];

  final ResponsiveUtils responsiveUtils;

  const EmailListSkeleton({super.key, required this.responsiveUtils});

  @override
  Widget build(BuildContext context) {
    // Same layout choice as the real list: one line only on web desktop.
    final isDesktop = responsiveUtils.isWebDesktop(context);
    final compactRow = PlatformInfo.isWeb
        ? _CompactRowSkeleton.web(responsiveUtils.isTablet(context))
        : _CompactRowSkeleton.app(context, responsiveUtils);

    return SkeletonAfterDelay(
      child: SkeletonShimmer(
        semanticLabel: AppLocalizations.of(context).loadingPleaseWait,
        child: ListView.builder(
          // No item count: the list builds as many rows as the viewport holds.
          physics: const NeverScrollableScrollPhysics(),
          padding: isDesktop ? _DesktopRowSkeleton.listPadding : compactRow.listPadding,
          itemBuilder: (_, index) {
            final widthFactor = _lineWidthFactors[index % _lineWidthFactors.length];
            return isDesktop
                ? _DesktopRowSkeleton(widthFactor: widthFactor)
                : compactRow.withWidthFactor(widthFactor);
          },
        ),
      ),
    );
  }
}

/// One line on desktop: checkbox, star, avatar, sender column, subject and
/// date, at the offsets of the real row.
class _DesktopRowSkeleton extends StatelessWidget {
  static const EdgeInsetsGeometry listPadding = EdgeInsetsDirectional.only(start: 20, end: 16);

  final double widthFactor;

  const _DesktopRowSkeleton({required this.widthFactor});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          const SkeletonBox(width: 16, height: 16),
          const SizedBox(width: 12),
          const SkeletonBox(width: 16, height: 16),
          const SizedBox(width: 60),
          const SkeletonBox.circle(size: 32),
          const SizedBox(width: 10),
          SizedBox(
            width: 160,
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: widthFactor + 0.3,
              child: const SkeletonBox(height: 14),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: widthFactor + 0.2,
              child: const SkeletonBox(height: 12),
            ),
          ),
          const SizedBox(width: 24),
          const SkeletonBox(width: 48, height: 12),
        ],
      ),
    );
  }
}

/// Three lines beside the avatar on mobile and tablet: sender and date,
/// subject, preview. The web and app rows differ in avatar size and spacing.
class _CompactRowSkeleton extends StatelessWidget {
  final EdgeInsetsGeometry listPadding;
  final double avatarSize;
  final double avatarGap;
  final double widthFactor;

  const _CompactRowSkeleton({
    required this.listPadding,
    required this.avatarSize,
    required this.avatarGap,
    this.widthFactor = 0.5,
  });

  /// Matches `EmailTileBuilder` (the `ListTile` of the mobile apps).
  _CompactRowSkeleton.app(BuildContext context, ResponsiveUtils responsiveUtils)
      : this(
          listPadding: ItemEmailTileStyles.getMobilePaddingItemList(context, responsiveUtils),
          avatarSize: ItemEmailTileStyles.avatarIconSize,
          avatarGap: ItemEmailTileStyles.horizontalTitleGap,
        );

  /// Matches the mobile and tablet rows of the web `EmailTileBuilder`.
  _CompactRowSkeleton.web(bool isTablet)
      : this(
          listPadding: EdgeInsets.symmetric(horizontal: isTablet ? 24 : 12),
          avatarSize: 48,
          avatarGap: 12,
        );

  _CompactRowSkeleton withWidthFactor(double widthFactor) => _CompactRowSkeleton(
        listPadding: listPadding,
        avatarSize: avatarSize,
        avatarGap: avatarGap,
        widthFactor: widthFactor,
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SkeletonBox.circle(size: avatarSize),
          SizedBox(width: avatarGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: widthFactor,
                        child: const SkeletonBox(height: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const SkeletonBox(width: 48, height: 12),
                  ],
                ),
                const SizedBox(height: 8),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: widthFactor + 0.2,
                  child: const SkeletonBox(height: 12),
                ),
                const SizedBox(height: 8),
                const FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 0.9,
                  child: SkeletonBox(height: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
