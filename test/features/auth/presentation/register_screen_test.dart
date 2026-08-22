import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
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

  Widget createTestWidget() {
    return ProviderScope(
      overrides: [
        authNotifierProvider.overrideWith((ref) => mockAuthNotifier),
      ],
      child: const MaterialApp(
        home: RegisterScreen(),
      ),
    );
  }

  group('RegisterScreen Widget Tests', () {
    testWidgets('renders all fields and brand elements', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());

      expect(find.text('Create Account'), findsNWidgets(2)); // Card Title + Button Text
      expect(find.text('Get started with TaskFlow today'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Full Name'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Email Address'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Create Account'), findsOneWidget);
    });

    testWidgets('validation triggers for empty fields on submission', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());

      // Tap Create Account immediately
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pump();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('validation triggers for malformed email and short password', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());

      // Enter invalid credentials
      await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'Ava');
      await tester.enterText(find.widgetWithText(TextFormField, 'Email Address'), 'bademail');
      await tester.enterText(find.widgetWithText(TextFormField, 'Password'), '123');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pump();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('submits values and calls register on notifier', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      when(() => mockAuthNotifier.register('Ava Thompson', 'ava@test.com', 'Password123!'))
          .thenAnswer((_) async {});

      await tester.pumpWidget(createTestWidget());

      // Enter valid credentials
      await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'Ava Thompson');
      await tester.enterText(find.widgetWithText(TextFormField, 'Email Address'), 'ava@test.com');
      await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'Password123!');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pump();

      verify(() => mockAuthNotifier.register('Ava Thompson', 'ava@test.com', 'Password123!')).called(1);
    });

    testWidgets('renders progress spinner during loading state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      mockAuthNotifier = MockAuthNotifier();
      mockAuthNotifier.state = const AuthState.loading();

      await tester.pumpWidget(createTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Create Account'), findsNothing);

      // Fields should be disabled
      final emailField = tester.widget<TextField>(find.descendant(
        of: find.widgetWithText(TextFormField, 'Email Address'),
        matching: find.byType(TextField),
      ));
      expect(emailField.enabled, isFalse);
    });

    testWidgets('displays error card on authentication failures', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      mockAuthNotifier = MockAuthNotifier();
      mockAuthNotifier.state = const AuthState.error('Failed to create account.');

      await tester.pumpWidget(createTestWidget());

      expect(find.text('Failed to create account.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets('toggles password visibility icon clicks', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(createTestWidget());

      var passwordField = tester.widget<TextField>(find.descendant(
        of: find.widgetWithText(TextFormField, 'Password'),
        matching: find.byType(TextField),
      ));
      expect(passwordField.obscureText, isTrue);

      await tester.tap(find.byIcon(Icons.visibility_off_outlined));
      await tester.pump();

      passwordField = tester.widget<TextField>(find.descendant(
        of: find.widgetWithText(TextFormField, 'Password'),
        matching: find.byType(TextField),
      ));
      expect(passwordField.obscureText, isFalse);
    });
  });
}
