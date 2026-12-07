import 'package:core/presentation/views/loading/skeleton_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:tmail_ui_user/main/localizations/app_localizations.dart';

/// Rows of grey lines, with an optional leading shape, while a list loads.
class ListSkeleton extends StatelessWidget {
  final int rowCount;
  final double rowHeight;
  final Widget? leading;
  final bool hasSecondLine;
  final EdgeInsetsGeometry padding;

  const ListSkeleton({
    super.key,
    required this.rowCount,
    required this.rowHeight,
    this.leading,
    this.hasSecondLine = false,
    this.padding = EdgeInsets.zero,
  });

  /// Folder rows of a mailbox tree: an icon and a name.
  const ListSkeleton.tree({
    super.key,
    this.rowCount = 8,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 16),
  }) : rowHeight = 40,
       leading = const SkeletonBox(width: 20, height: 20),
       hasSecondLine = false;

  /// Lines of a paragraph, such as the body of an email.
  const ListSkeleton.paragraph({
    super.key,
    this.rowCount = 7,
    this.padding = const EdgeInsets.all(16),
  }) : rowHeight = 24,
       leading = null,
       hasSecondLine = false;

  /// Contact rows: an avatar, a name and an address.
  const ListSkeleton.contacts({
    super.key,
    this.rowCount = 3,
    this.padding = const EdgeInsets.symmetric(vertical: 8),
  }) : rowHeight = 56,
       leading = const SkeletonBox.circle(size: 40),
       hasSecondLine = true;

  @override
  Widget build(BuildContext context) {
    return SkeletonAfterDelay(
      child: SkeletonShimmer(
        semanticLabel: AppLocalizations.of(context).loadingPleaseWait,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(rowCount, _buildRow),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(int index) {
    final widthFactor = SkeletonBox.lineWidthFactors[index % SkeletonBox.lineWidthFactors.length];
    return SizedBox(
      height: rowHeight,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(leading == null ? widthFactor + 0.4 : widthFactor, 14),
                if (hasSecondLine) ...[
                  const SizedBox(height: 8),
                  _line(widthFactor + 0.2, 12),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(double widthFactor, double height) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor.clamp(0.0, 1.0),
      child: SkeletonBox(height: height),
    );
  }
}
