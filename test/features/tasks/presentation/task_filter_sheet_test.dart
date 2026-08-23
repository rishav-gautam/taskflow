import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/domain/entities/entities.dart';
import 'package:taskflow/domain/usecases/usecases.dart';
import 'package:taskflow/features/tasks/presentation/task_list_page.dart';
import 'package:taskflow/features/tasks/presentation/widgets/task_filter_sheet.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockGetProjectUseCase extends Mock implements GetProjectUseCase {}
class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}
class MockGetOrganizationMembersUseCase extends Mock
    implements GetOrganizationMembersUseCase {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _projectId = 'p_1';
const _orgId = 'org_1';

Project _project() => Project(
      id: _projectId,
      orgId: _orgId,
      name: 'tokenizer',
      description: 'tokenizer design',
      taskCount: 1,
      status: ProjectStatus.active,
      createdAt: DateTime(2025),
    );

Task _task() => Task(
      id: 't_1',
      projectId: _projectId,
      title: 'Design UI',
      description: 'desc',
      status: TaskStatus.todo,
      priority: TaskPriority.high,
      assigneeId: 'u_1',
      dueDate: DateTime(2025, 12, 31),
      createdAt: DateTime(2025),
    );

User _user() => const User(
      id: 'u_1',
      name: 'Jane Doe',
      email: 'jane@test.com',
      avatarUrl: '',
    );

void main() {
  late MockGetProjectUseCase mockGetProject;
  late MockGetTasksUseCase mockGetTasks;
  late MockGetOrganizationMembersUseCase mockGetMembers;

  setUpAll(() {
    registerFallbackValue(_task());
    registerFallbackValue('');
  });

  setUp(() {
    mockGetProject = MockGetProjectUseCase();
    mockGetTasks = MockGetTasksUseCase();
    mockGetMembers = MockGetOrganizationMembersUseCase();

    // Default stubbing
    when(() => mockGetTasks(any())).thenAnswer((_) async => [_task()]);
    when(() => mockGetMembers(any())).thenAnswer((_) async => [_user()]);
  });

  group('31.07 — TaskFilterSheet and Filter UI Tests', () {
    ProviderContainer makeContainer() {
      return ProviderContainer(
        overrides: [
          getProjectUseCaseProvider.overrideWithValue(mockGetProject),
          getTasksUseCaseProvider.overrideWithValue(mockGetTasks),
          getOrganizationMembersUseCaseProvider.overrideWithValue(mockGetMembers),
        ],
      );
    }

    Widget buildPage(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/projects/$_projectId/tasks',
            routes: [
              GoRoute(
                path: '/projects/:id/tasks',
                builder: (context, state) => const TaskListPage(
                  projectId: _projectId,
                ),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('31.01 - 31.04 — opens filter sheet and renders all input options', (tester) async {
      when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Tap on filter list action icon in AppBar
      await tester.tap(find.byIcon(Icons.filter_list_rounded));
      await tester.pumpAndSettle();

      // Verify that TaskFilterSheet is visible
      expect(find.byType(TaskFilterSheet), findsOneWidget);
      expect(find.text('Filter Tasks'), findsOneWidget);
      
      // Verify filters sections are rendered
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Priority'), findsOneWidget);
      expect(find.text('Assignee'), findsOneWidget);
      expect(find.text('Due Date Range'), findsOneWidget);
    });

    testWidgets('31.05 — applying a filter shows badge in AppBar and filter chip in active filters bar', (tester) async {
      when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Open filter bottom sheet
      await tester.tap(find.byIcon(Icons.filter_list_rounded));
      await tester.pumpAndSettle();

      // Select 'TODO' status choice chip inside the sheet
      await tester.tap(find.widgetWithText(ChoiceChip, 'TODO'));
      await tester.pumpAndSettle();

      // Select 'HIGH' priority choice chip inside the sheet
      await tester.tap(find.widgetWithText(ChoiceChip, 'HIGH'));
      await tester.pumpAndSettle();

      // Tap 'Apply Filters' button
      await tester.tap(find.text('Apply Filters'));
      await tester.pumpAndSettle();

      // Active filters bar should render Status & Priority InputChips
      expect(find.text('Status: TODO'), findsOneWidget);
      expect(find.text('Priority: HIGH'), findsOneWidget);
    });

    testWidgets('31.06 — clear filters via reset button or close chip deletes the filter', (tester) async {
      when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Open filter sheet and apply TODO status
      await tester.tap(find.byIcon(Icons.filter_list_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'TODO'));
      await tester.tap(find.text('Apply Filters'));
      await tester.pumpAndSettle();

      expect(find.text('Status: TODO'), findsOneWidget);

      // Reset the filter by tapping the delete icon on the Status input chip
      await tester.tap(find.byIcon(Icons.clear).first);
      await tester.pumpAndSettle();

      // The active status chip should be gone
      expect(find.text('Status: TODO'), findsNothing);
    });

    testWidgets('Reset All clears all filters inside the sheet', (tester) async {
      when(() => mockGetProject(_projectId)).thenAnswer((_) async => _project());

      final container = makeContainer();
      await tester.pumpWidget(buildPage(container));
      await tester.pumpAndSettle();

      // Open sheet and select choices
      await tester.tap(find.byIcon(Icons.filter_list_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'TODO'));
      
      // Reset choices inside the sheet
      await tester.tap(find.text('Reset All'));
      await tester.pumpAndSettle();

      // Apply and verify no active filter tags are rendered
      await tester.tap(find.text('Apply Filters'));
      await tester.pumpAndSettle();

      expect(find.byType(InputChip), findsNothing);
    });
  });
}
