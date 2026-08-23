import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/providers.dart';
import '../../domain/entities/entities.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/state/auth_state.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/debug/presentation/debug_settings_screen.dart';
import '../../features/notifications/presentation/notification_list_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/project/presentation/project_details_screen.dart';
import '../../features/projects/presentation/create_project_screen.dart';
import '../../features/projects/presentation/edit_project_screen.dart';
import '../../features/projects/presentation/project_list_page.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/task/presentation/task_details_screen.dart';
import '../../features/tasks/presentation/task_create_page.dart';
import '../../features/tasks/presentation/task_edit_page.dart';
import '../../features/tasks/presentation/task_list_page.dart';

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen<AuthState>(
      authNotifierProvider,
      (_, __) => notifyListeners(),
    );
  }
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) {
  return RouterNotifier(ref);
});

String? handleRedirect(AuthState authState, String matchedLocation) {
  return authState.when(
    initial: () => '/splash',
    loading: () {
      if (matchedLocation == '/splash') return null;
      return '/splash';
    },
    authenticated: (_) {
      if (matchedLocation == '/splash' || matchedLocation == '/login' || matchedLocation == '/register') {
        return '/';
      }
      return null;
    },
    unauthenticated: () {
      if (matchedLocation == '/login' || matchedLocation == '/register') return null;
      return '/login';
    },
    error: (_) {
      if (matchedLocation == '/login' || matchedLocation == '/register') return null;
      return '/login';
    },
  );
}

CustomTransitionPage<void> buildTransitionPage({
  required Widget child,
  required GoRouterState state,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(routerNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshListenable,
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => buildTransitionPage(
          child: const SplashScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => buildTransitionPage(
          child: const LoginScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const ProjectListPage(),
      ),
      // Static route must precede '/projects/:id' so 'new' is not captured as an id.
      GoRoute(
        path: '/projects/new',
        builder: (context, state) => const CreateProjectScreen(),
      ),
      GoRoute(
        path: '/projects/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ProjectDetailsScreen(id: id);
        },
      ),
      // Edit is a distinct 3-segment path; the current project is passed via
      // `extra` when navigating from details, and re-fetched by id otherwise.
      GoRoute(
        path: '/projects/:id/edit',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final initial = state.extra is Project ? state.extra as Project : null;
          return EditProjectScreen(id: id, initialProject: initial);
        },
      ),
      GoRoute(
        path: '/projects/:id/tasks',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final initial = state.extra is Project ? state.extra as Project : null;
          return TaskListPage(projectId: id, initialProject: initial);
        },
      ),
      GoRoute(
        path: '/projects/:id/tasks/new',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return TaskCreatePage(projectId: id);
        },
      ),
      GoRoute(
        path: '/projects/:id/tasks/:taskId/edit',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final taskId = state.pathParameters['taskId'] ?? '';
          return TaskEditPage(projectId: id, taskId: taskId);
        },
      ),
      GoRoute(
        path: '/projects/:id/tasks/:taskId',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final taskId = state.pathParameters['taskId'] ?? '';
          return TaskDetailsScreen(projectId: id, taskId: taskId);
        },
      ),
      GoRoute(
        path: '/debug',
        builder: (context, state) => const DebugSettingsScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationListScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      return handleRedirect(authState, state.matchedLocation);
    },
  );
});
