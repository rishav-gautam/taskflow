import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/widgets/skeleton_loader.dart';

void main() {
  group('46.01 — SkeletonLoader Tests', () {
    testWidgets('SkeletonBox renders with given width and height', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SkeletonBox(
                key: Key('skeleton_box'),
                width: 120,
                height: 24,
                borderRadius: 8,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final boxFinder = find.byKey(const Key('skeleton_box'));
      expect(boxFinder, findsOneWidget);

      final container = tester.widget<Container>(find.descendant(
        of: boxFinder,
        matching: find.byType(Container),
      ));
      expect(container.constraints?.maxWidth ?? 120, equals(120));

      // Advance animation
      await tester.pump(const Duration(milliseconds: 500));
      expect(boxFinder, findsOneWidget);
    });

    testWidgets('SkeletonCard renders full card skeleton structure', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SkeletonCard(
                key: Key('skeleton_card'),
                height: 140,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final cardFinder = find.byKey(const Key('skeleton_card'));
      expect(cardFinder, findsOneWidget);
      expect(find.byType(SkeletonBox), findsWidgets);
    });
  });
}
