import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/app/router/app_router.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/features/auth/state/auth_state.dart';

void main() {
  group('GoRouter handleRedirect logic tests', () {
    test('initial auth state redirects to /splash', () {
      final path = handleRedirect(const AuthState.initial(), '/splash');
      expect(path, equals('/splash'));
    });

    test('loading auth state redirects to /splash if not already there', () {
      // If already on /splash, stay there (return null)
      expect(handleRedirect(const AuthState.loading(), '/splash'), isNull);

      // If on other route, redirect to /splash
      expect(handleRedirect(const AuthState.loading(), '/login'), equals('/splash'));
      expect(handleRedirect(const AuthState.loading(), '/'), equals('/splash'));
    });

    test('unauthenticated redirects to /login if not already there', () {
      // If on login or register, stay there
      expect(handleRedirect(const AuthState.unauthenticated(), '/login'), isNull);
      expect(handleRedirect(const AuthState.unauthenticated(), '/register'), isNull);

      // Otherwise, redirect to /login
      expect(handleRedirect(const AuthState.unauthenticated(), '/'), equals('/login'));
      expect(handleRedirect(const AuthState.unauthenticated(), '/splash'), equals('/login'));
    });

    test('authenticated redirects to / from login or splash, otherwise stay', () {
      const user = User(id: 'u_1', name: 'Ava', email: 'ava@test.com', avatarUrl: '');
      const auth = AuthState.authenticated(user);

      // Redirects to / from /splash, /login or /register
      expect(handleRedirect(auth, '/splash'), equals('/'));
      expect(handleRedirect(auth, '/login'), equals('/'));
      expect(handleRedirect(auth, '/register'), equals('/'));

      // Stays on deep links
      expect(handleRedirect(auth, '/'), isNull);
      expect(handleRedirect(auth, '/projects/proj_1'), isNull);
    });

    test('error redirects to /login if not already there', () {
      const auth = AuthState.error('Auth failed');

      expect(handleRedirect(auth, '/login'), isNull);
      expect(handleRedirect(auth, '/register'), isNull);
      expect(handleRedirect(auth, '/'), equals('/login'));
      expect(handleRedirect(auth, '/splash'), equals('/login'));
    });
  });
}
