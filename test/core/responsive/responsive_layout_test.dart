import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/core/utils/responsive.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:taskflow/domain/repositories/user_repository.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/notifications/state/notification_notifier.dart';
import 'package:taskflow/features/notifications/state/notification_state.dart';
import 'package:taskflow/features/projects/presentation/project_list_page.dart';
import 'package:taskflow/features/projects/state/project_list_state.dart';
import 'package:taskflow/features/tasks/presentation/task_list_page.dart';
import 'package:taskflow/features/tasks/state/task_list_state.dart';
import 'package:taskflow/features/tasks/state/task_notifier.dart';

class MockProjectRepository extends Mock implements ProjectRepository {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockUserRepository extends Mock implements UserRepository {}
class MockSecureStorage extends Mock implements SecureStorage {}
class MockMockDataSource extends Mock implements MockDataSource {}
class MockAuthRepository extends Mock implements AuthRepository {}
class MockGetProjectsUseCase extends Mock implements GetProjectsUseCase {}

void main() {
  group('44.01 & 44.02 — Responsive Breakpoint Tests', () {
    testWidgets('identifies phone viewport correctly', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late bool isMobile;
      late bool isTablet;
      late bool isDesktop;
      late ScreenType type;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              isMobile = Responsive.isMobile(context);
              isTablet = Responsive.isTablet(context);
              isDesktop = Responsive.isDesktop(context);
              type = Responsive.getScreenType(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(isMobile, isTrue);
      expect(isTablet, isFalse);
      expect(isDesktop, isFalse);
      expect(type, equals(ScreenType.mobile));
    });

    testWidgets('identifies tablet viewport correctly', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late bool isMobile;
      late bool isTablet;
      late bool isDesktop;
      late ScreenType type;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              isMobile = Responsive.isMobile(context);
              isTablet = Responsive.isTablet(context);
              isDesktop = Responsive.isDesktop(context);
              type = Responsive.getScreenType(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(isMobile, isFalse);
      expect(isTablet, isTrue);
      expect(isDesktop, isFalse);
      expect(type, equals(ScreenType.tablet));
    });

    testWidgets('identifies desktop viewport correctly', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late bool isMobile;
      late bool isTablet;
      late bool isDesktop;
      late ScreenType type;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              isMobile = Responsive.isMobile(context);
              isTablet = Responsive.isTablet(context);
              isDesktop = Responsive.isDesktop(context);
              type = Responsive.getScreenType(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(isMobile, isFalse);
      expect(isTablet, isFalse);
      expect(isDesktop, isTrue);
      expect(type, equals(ScreenType.desktop));
    });
  });

  group('44.05 — ResponsiveContainer Tests', () {
    testWidgets('constrains width to maxWidth on wider viewports', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ResponsiveContainer(
              maxWidth: 800,
              child: SizedBox(
                width: double.infinity,
                height: 100,
                key: Key('constrained_box'),
              ),
            ),
          ),
        ),
      );

      final renderBox = tester.renderObject<RenderBox>(find.byKey(const Key('constrained_box')));
      expect(renderBox.size.width, equals(800));
    });
  });

  group('44.03 & 44.04 — Adaptive Multi-Column Grid Layout Tests', () {
    late MockProjectRepository mockProjRepo;
    late MockSecureStorage mockStorage;
    late MockTaskRepository mockTaskRepo;
    late MockUserRepository mockUserRepo;

    final testProjects = [
      Project(
        id: 'p1',
        orgId: 'org_1',
        name: 'Alpha Project',
        description: 'First test project',
        status: ProjectStatus.active,
        taskCount: 0,
        createdAt: DateTime(2025, 1, 1),
      ),
      Project(
        id: 'p2',
        orgId: 'org_1',
        name: 'Beta Project',
        description: 'Second test project',
        status: ProjectStatus.active,
        taskCount: 0,
        createdAt: DateTime(2025, 1, 2),
      ),
    ];

    setUp(() {
      mockProjRepo = MockProjectRepository();
      mockStorage = MockSecureStorage();
      mockTaskRepo = MockTaskRepository();
      mockUserRepo = MockUserRepository();

      when(() => mockStorage.getSessionMetadata()).thenAnswer(
        (_) async => {
          'user_id': 'user_1',
          'org_id': 'org_1',
          'role': 'org_admin',
        },
      );
      when(() => mockProjRepo.getProjects('org_1')).thenAnswer((_) async => testProjects);
      when(() => mockUserRepo.getOrganizationMembers('org_1')).thenAnswer((_) async => []);
      when(() => mockTaskRepo.getTasksByProject('p1')).thenAnswer((_) async => []);
    });

    testWidgets('44.03 — ProjectListPage renders SliverGrid on tablet and SliverList on mobile', (tester) async {
      // 1. Tablet Viewport
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          projectRepositoryProvider.overrideWithValue(mockProjRepo),
          secureStorageProvider.overrideWithValue(mockStorage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SliverGrid), findsOneWidget);

      // 2. Mobile Viewport
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: ProjectListPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SliverList), findsOneWidget);
    });
  });
}
