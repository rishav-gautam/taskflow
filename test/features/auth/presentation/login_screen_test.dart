import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/features/auth/presentation/login_screen.dart';
import 'package:taskflow/features/auth/state/auth_notifier.dart';
import 'package:taskflow/features/auth/state/auth_state.dart';

class MockAuthNotifier extends StateNotifier<AuthState> with Mock implements AuthNotifier {
  MockAuthNotifier() : super(const AuthState.initial());
}

void main() {
  late MockAuthNotifier mockAuthNotifier;

  setUp(() {
    mockAuthNotifier = MockAuthNotifier();
  });

  Widget createTestWidget() {
    return ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith((ref) => mockAuthNotifier),
      ],
      child: const MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('renders all fields and brand elements', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Sign in to manage your team projects'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Email Address'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Sign In'), findsOneWidget);
    });

    testWidgets('validation triggers for empty fields on submission', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Tap Sign In immediately
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('validation triggers for malformed email and short password', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Enter invalid credentials
      await tester.enterText(find.widgetWithText(TextFormField, 'Email Address'), 'bademail');
      await tester.enterText(find.widgetWithText(TextFormField, 'Password'), '123');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('submits values and calls login on notifier', (WidgetTester tester) async {
      when(() => mockAuthNotifier.login('ava@test.com', 'Password123!'))
          .thenAnswer((_) async {});

      await tester.pumpWidget(createTestWidget());

      // Enter valid credentials
      await tester.enterText(find.widgetWithText(TextFormField, 'Email Address'), 'ava@test.com');
      await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'Password123!');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pump();

      verify(() => mockAuthNotifier.login('ava@test.com', 'Password123!')).called(1);
    });

    testWidgets('renders progress spinner during loading state', (WidgetTester tester) async {
      mockAuthNotifier = MockAuthNotifier();
      // Set to loading state
      mockAuthNotifier.state = const AuthState.loading();

      await tester.pumpWidget(createTestWidget());

      // CircularProgressIndicator should be visible inside the button
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Sign In'), findsNothing);

      // Fields should be disabled
      final emailField = tester.widget<TextField>(find.descendant(
        of: find.widgetWithText(TextFormField, 'Email Address'),
        matching: find.byType(TextField),
      ));
      expect(emailField.enabled, isFalse);
    });

    testWidgets('displays error card on authentication failures', (WidgetTester tester) async {
      mockAuthNotifier = MockAuthNotifier();
      mockAuthNotifier.state = const AuthState.error('Invalid email or password.');

      await tester.pumpWidget(createTestWidget());

      expect(find.text('Invalid email or password.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('toggles password visibility icon clicks', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      // Should be obscure by default
      var passwordField = tester.widget<TextField>(find.descendant(
        of: find.widgetWithText(TextFormField, 'Password'),
        matching: find.byType(TextField),
      ));
      expect(passwordField.obscureText, isTrue);

      // Tap toggler suffix icon
      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      // Should be visible now
      passwordField = tester.widget<TextField>(find.descendant(
        of: find.widgetWithText(TextFormField, 'Password'),
        matching: find.byType(TextField),
      ));
      expect(passwordField.obscureText, isFalse);
    });
  });
}
