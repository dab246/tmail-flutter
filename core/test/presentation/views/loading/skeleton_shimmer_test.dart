import 'package:core/presentation/views/loading/skeleton_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const shapeKey = Key('skeleton_shape');

Widget makeTestableWidget(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('SkeletonAfterDelay', skeletonAfterDelayTests);
  group('SkeletonShimmer', skeletonShimmerTests);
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
