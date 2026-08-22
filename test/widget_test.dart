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

    // Initial state is loading/initial, which redirects to the splash route showing 'Splash Screen'
    await tester.pumpAndSettle();
    expect(find.text('Splash Screen'), findsOneWidget);
  });
}
