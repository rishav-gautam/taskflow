import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/features/auth/presentation/login_screen.dart';
import 'package:taskflow/features/auth/presentation/register_screen.dart';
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

  Widget buildLoginScreen() {
    return ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith((ref) => mockAuthNotifier),
      ],
      child: const MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  Widget buildRegisterScreen() {
    return ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith((ref) => mockAuthNotifier),
      ],
      child: const MaterialApp(
        home: RegisterScreen(),
      ),
    );
  }

  group('48.01 — Empty Login Validation', () {
    testWidgets('shows validation errors when fields are empty and sign in is clicked', (tester) async {
      await tester.pumpWidget(buildLoginScreen());
      await tester.pumpAndSettle();

      final signInButton = find.widgetWithText(ElevatedButton, 'Sign In');
      expect(signInButton, findsOneWidget);

      await tester.tap(signInButton);
      await tester.pumpAndSettle();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
      verifyNever(() => mockAuthNotifier.login(any(), any()));
    });
  });

  group('48.02 — Invalid Email Validation', () {
    testWidgets('shows error when email format is invalid', (tester) async {
      await tester.pumpWidget(buildLoginScreen());
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'invalid-email');
      await tester.enterText(fields.last, 'Password123!');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      verifyNever(() => mockAuthNotifier.login(any(), any()));
    });
  });

  group('48.03 — Invalid Password Validation', () {
    testWidgets('shows error when password length is less than 6', (tester) async {
      await tester.pumpWidget(buildLoginScreen());
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'user@test.com');
      await tester.enterText(fields.last, '12345');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
      verifyNever(() => mockAuthNotifier.login(any(), any()));
    });
  });

  group('48.04 — Login Error State Display', () {
    testWidgets('displays error card when AuthState is error', (tester) async {
      mockAuthNotifier.state = const AuthState.error('Invalid email or password');

      await tester.pumpWidget(buildLoginScreen());
      await tester.pumpAndSettle();

      expect(find.text('Invalid email or password'), findsOneWidget);
    });
  });

  group('48.05 — Login Success Submission', () {
    testWidgets('submits valid credentials to authNotifier', (tester) async {
      when(() => mockAuthNotifier.login('sarah@example.com', 'Password123!'))
          .thenAnswer((_) async {});

      await tester.pumpWidget(buildLoginScreen());
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'sarah@example.com');
      await tester.enterText(fields.last, 'Password123!');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
      await tester.pumpAndSettle();

      verify(() => mockAuthNotifier.login('sarah@example.com', 'Password123!')).called(1);
    });
  });

  group('48.06 — Register Screen Validation', () {
    testWidgets('validates required name, email and password on register screen', (tester) async {
      await tester.pumpWidget(buildRegisterScreen());
      await tester.pumpAndSettle();

      final signUpButton = find.widgetWithText(ElevatedButton, 'Create Account');
      expect(signUpButton, findsOneWidget);

      await tester.tap(signUpButton);
      await tester.pumpAndSettle();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });
  });
}
