import 'dart:async';

import 'package:core/presentation/extensions/color_extension.dart';
import 'package:flutter/material.dart';

/// Placeholder shapes of content that is loading: hidden to screen readers,
/// announced once by [semanticLabel], and still when the platform asks for
/// reduced motion.
class SkeletonShimmer extends StatefulWidget {
  final Widget child;
  final String? semanticLabel;

  const SkeletonShimmer({
    super.key,
    required this.child,
    this.semanticLabel,
  });

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const Duration _period = Duration(milliseconds: 1500);

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _period);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateMotion();
  }

  @override
  void didChangeAccessibilityFeatures() => _updateMotion();

  void _updateMotion() {
    // iOS Reduce Motion only sets reduceMotion, Android and web set disableAnimations.
    final reduceMotion = MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    if (reduceMotion) {
      // reset, not stop: a stopped sweep would freeze its band mid-row.
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the per-frame sweep from repainting the screen around it.
    return RepaintBoundary(
      child: Semantics(
        label: widget.semanticLabel,
        liveRegion: widget.semanticLabel != null,
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _controller,
            child: widget.child,
            builder: (context, child) => ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) => LinearGradient(
                colors: SkeletonColors.of(context).sweep,
                stops: const [0.35, 0.5, 0.65],
                transform: _SlidingGradientTransform(_controller.value),
              ).createShader(bounds),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double progress;

  const _SlidingGradientTransform(this.progress);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (progress * 2 - 1), 0, 0);
  }
}

/// Skeleton colours for the light or dark theme.
class SkeletonColors {
  static const SkeletonColors light = SkeletonColors._(
    block: AppColor.colorDividerEmailView,
    highlight: AppColor.grayBackgroundColor,
  );

  // Blocks use the dark palette's divider (white 16%), the half-grey band dims them to about its hover (white 8%).
  static const SkeletonColors dark = SkeletonColors._(
    block: Color(0x29FFFFFF),
    highlight: Color(0xFF808080),
  );

  final Color block;
  final Color highlight;

  const SkeletonColors._({required this.block, required this.highlight});

  static SkeletonColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  // srcATop paints the sweep at the block's own alpha, so only opaque colours of different shades show a band.
  List<Color> get sweep => [block.withAlpha(0xFF), highlight, block.withAlpha(0xFF)];
}

/// A grey block standing for a line of text, an icon or an avatar.
class SkeletonBox extends StatelessWidget {
  /// Width factors for successive text lines, so they are not all as long.
  static const List<double> lineWidthFactors = [0.48, 0.62, 0.40, 0.55, 0.44, 0.58, 0.36, 0.52];

  final double? width;
  final double height;
  final BoxShape shape;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
  }) : shape = BoxShape.rectangle;

  const SkeletonBox.circle({super.key, required double size})
      : width = size,
        height = size,
        shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: SkeletonColors.of(context).block,
        shape: shape,
        borderRadius: shape == BoxShape.rectangle
            ? const BorderRadius.all(Radius.circular(4))
            : null,
      ),
    );
  }
}

/// Shows [child] only once [delay] has passed, so a fast load never flashes
/// a skeleton.
class SkeletonAfterDelay extends StatefulWidget {
  static const Duration defaultDelay = Duration(milliseconds: 150);

  final Widget child;
  final Duration delay;

  const SkeletonAfterDelay({
    super.key,
    required this.child,
    this.delay = defaultDelay,
  });

  @override
  State<SkeletonAfterDelay> createState() => _SkeletonAfterDelayState();
}

class _SkeletonAfterDelayState extends State<SkeletonAfterDelay> {
  Timer? _timer;
  late bool _isElapsed = widget.delay <= Duration.zero;

  @override
  void initState() {
    super.initState();
    if (!_isElapsed) {
      _timer = Timer(widget.delay, () => setState(() => _isElapsed = true));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isElapsed ? widget.child : const SizedBox.shrink();
  }
}
