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
    with SingleTickerProviderStateMixin {
  static const Duration _period = Duration(milliseconds: 1500);
  static const List<Color> _gradientColors = [
    SkeletonBox.color,
    AppColor.grayBackgroundColor,
    SkeletonBox.color,
  ];

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      // reset, not stop: a stopped sweep would freeze its band mid-row.
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      liveRegion: widget.semanticLabel != null,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) => ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              colors: _gradientColors,
              stops: const [0.35, 0.5, 0.65],
              transform: _SlidingGradientTransform(_controller.value),
            ).createShader(bounds),
            child: child,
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

/// A grey block standing for a line of text, an icon or an avatar.
class SkeletonBox extends StatelessWidget {
  static const Color color = AppColor.colorDividerEmailView;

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
        color: color,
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
