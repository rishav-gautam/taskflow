import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/features/auth/state/auth_notifier.dart';
import 'package:taskflow/features/auth/state/auth_state.dart';
import 'package:taskflow/features/splash/presentation/splash_screen.dart';

class MockAuthNotifier extends StateNotifier<AuthState> with Mock implements AuthNotifier {
  MockAuthNotifier() : super(const AuthState.initial());
}

void main() {
  late MockAuthNotifier mockAuthNotifier;

  setUp(() {
    mockAuthNotifier = MockAuthNotifier();
    when(() => mockAuthNotifier.restoreSession()).thenAnswer((_) async {});
  });

  testWidgets('SplashScreen renders brand elements and triggers session check', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authNotifierProvider.overrideWith((ref) => mockAuthNotifier),
        ],
        child: const MaterialApp(
          home: SplashScreen(),
        ),
      ),
    );

    // Verify logo icon and brand text is visible
    expect(find.byIcon(Icons.offline_bolt_rounded), findsOneWidget);
    expect(find.text('TaskFlow'), findsOneWidget);
    expect(find.text('Accelerate Your Workflow'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Let animation run
    await tester.pump();

    // Verify restoreSession was called exactly once on load
    verify(() => mockAuthNotifier.restoreSession()).called(1);
  });
}
