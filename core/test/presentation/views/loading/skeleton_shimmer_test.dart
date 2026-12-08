import 'dart:ui' as ui;

import 'package:core/presentation/views/loading/skeleton_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const shapeKey = Key('skeleton_shape');

Widget makeTestableWidget(
  Widget child, {
  bool disableAnimations = false,
  Brightness brightness = Brightness.light,
}) {
  return MaterialApp(
    theme: ThemeData(brightness: brightness),
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('SkeletonAfterDelay', skeletonAfterDelayTests);
  group('SkeletonShimmer', skeletonShimmerTests);
  group('SkeletonShimmer under reduced motion', reducedMotionTests);
  group('SkeletonBox', skeletonBoxTests);
}

Color? boxColor(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.descendant(of: find.byKey(shapeKey), matching: find.byType(Container)),
  );
  return (container.decoration as BoxDecoration?)?.color;
}

void reducedMotionTests() {
  testWidgets('should not animate when the platform asks for reduced motion', (tester) async {
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonShimmer(child: SkeletonBox(key: shapeKey, height: 12)),
      disableAnimations: true,
    ));

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byKey(shapeKey), findsOneWidget);
  });

  testWidgets('should bring the sweep back to its start when reduced motion turns on mid-sweep', (tester) async {
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonShimmer(child: SkeletonBox(height: 12)),
    ));
    await tester.pump(const Duration(milliseconds: 750));
    final sweep = tester
        .widget<AnimatedBuilder>(find.descendant(
          of: find.byType(SkeletonShimmer),
          matching: find.byType(AnimatedBuilder),
        ))
        .listenable as AnimationController;
    expect(sweep.value, greaterThan(0));

    await tester.pumpWidget(makeTestableWidget(
      const SkeletonShimmer(child: SkeletonBox(height: 12)),
      disableAnimations: true,
    ));

    expect(tester.hasRunningAnimations, isFalse);
    expect(sweep.value, 0);
  });

  testWidgets('should not animate when iOS Reduce Motion is on', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(makeTestableWidget(
      const SkeletonShimmer(child: SkeletonBox(height: 12)),
    ));

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('should stop and start again when iOS Reduce Motion flips while shown', (tester) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonShimmer(child: SkeletonBox(height: 12)),
    ));
    expect(tester.hasRunningAnimations, isTrue);

    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);

    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });
}

void skeletonBoxTests() {
  for (final (brightness, colors) in [
    (Brightness.light, SkeletonColors.light),
    (Brightness.dark, SkeletonColors.dark),
  ]) {
    testWidgets('should use the ${brightness.name} theme colour', (tester) async {
      await tester.pumpWidget(makeTestableWidget(
        const SkeletonBox(key: shapeKey, height: 12),
        brightness: brightness,
      ));

      expect(boxColor(tester), colors.block);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('should paint a visible sweep in the ${brightness.name} theme', (tester) async {
      const boundaryKey = Key('boundary');
      await tester.pumpWidget(makeTestableWidget(
        brightness: brightness,
        const Center(
          child: RepaintBoundary(
            key: boundaryKey,
            child: SkeletonShimmer(child: SkeletonBox(width: 200, height: 10)),
          ),
        ),
      ));
      // Half a period puts the highlight in the middle of the box.
      await tester.pump(const Duration(milliseconds: 750));

      final pixels = await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(boundaryKey));
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        int pixelAt(int x) => bytes!.getUint32((5 * image.width + x) * 4);
        return (edge: pixelAt(4), middle: pixelAt(100));
      });

      expect(pixels!.middle, isNot(pixels.edge));
    });
  }

  test('should not reuse the light colours in the dark theme', () {
    expect(SkeletonColors.dark.block, isNot(SkeletonColors.light.block));
    expect(SkeletonColors.dark.highlight, isNot(SkeletonColors.light.highlight));
  });
}

void skeletonAfterDelayTests() {
  testWidgets('should show nothing before the delay and the child after it', (tester) async {
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonAfterDelay(child: SkeletonBox(key: shapeKey, height: 12)),
    ));

    expect(find.byKey(shapeKey), findsNothing);

    await tester.pump(SkeletonAfterDelay.defaultDelay);

    expect(find.byKey(shapeKey), findsOneWidget);
  });

  testWidgets('should not fail when disposed before the delay ends', (tester) async {
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonAfterDelay(child: SkeletonBox(key: shapeKey, height: 12)),
    ));
    await tester.pumpWidget(makeTestableWidget(const SizedBox.shrink()));
    await tester.pump(SkeletonAfterDelay.defaultDelay);

    expect(find.byKey(shapeKey), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('should show the child at once when the delay is zero', (tester) async {
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonAfterDelay(delay: Duration.zero, child: SkeletonBox(key: shapeKey, height: 12)),
    ));

    expect(find.byKey(shapeKey), findsOneWidget);
  });
}

void skeletonShimmerTests() {
  testWidgets('should animate when animations are enabled', (tester) async {
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonShimmer(child: SkeletonBox(height: 12)),
    ));

    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('should not repaint the content around it on each sweep frame', (tester) async {
    var siblingPaints = 0;
    await tester.pumpWidget(makeTestableWidget(
      Column(children: [
        CustomPaint(painter: _CountingPainter(() => siblingPaints++)),
        const SkeletonShimmer(child: SkeletonBox(height: 12)),
      ]),
    ));
    final paintsAfterFirstFrame = siblingPaints;

    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(siblingPaints, paintsAfterFirstFrame);
  });

  testWidgets('should expose only its label to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(makeTestableWidget(
      const SkeletonShimmer(
        semanticLabel: 'Loading',
        child: Text('hidden shape'),
      ),
      disableAnimations: true,
    ));

    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.bySemanticsLabel('hidden shape'), findsNothing);
    semantics.dispose();
  });
}

class _CountingPainter extends CustomPainter {
  final VoidCallback onPaint;

  _CountingPainter(this.onPaint);

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) => false;
}
