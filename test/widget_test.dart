import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/app.dart';

void main() {
  testWidgets('TaskFlowApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: TaskFlowApp(),
      ),
    );

    // Initial state is loading/initial, which redirects to the splash route showing 'TaskFlow'
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('TaskFlow'), findsOneWidget);
  });
}
