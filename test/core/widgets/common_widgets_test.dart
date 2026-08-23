import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/widgets/widgets.dart';
import 'package:taskflow/domain/entities/enums.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(body: child),
    );
  }

  group('43.01 — AppButton Tests', () {
    testWidgets('renders label and fires onPressed when clicked', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrap(
          AppButton(
            label: 'Submit',
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Submit'), findsOneWidget);
      await tester.tap(find.text('Submit'));
      expect(tapped, isTrue);
    });

    testWidgets('shows loading spinner when isLoading is true', (tester) async {
      await tester.pumpWidget(
        wrap(
          const AppButton(
            label: 'Loading Button',
            isLoading: true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading Button'), findsNothing);
    });

    testWidgets('does not fire onPressed when isDisabled is true', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrap(
          AppButton(
            label: 'Disabled',
            isDisabled: true,
            onPressed: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.text('Disabled'));
      expect(tapped, isFalse);
    });
  });

  group('43.02 — AppTextField Tests', () {
    testWidgets('renders label, hint and responds to typing', (tester) async {
      String value = '';
      await tester.pumpWidget(
        wrap(
          AppTextField(
            label: 'Email Address',
            hintText: 'user@example.com',
            onChanged: (v) => value = v,
          ),
        ),
      );

      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('user@example.com'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'test@test.com');
      expect(value, equals('test@test.com'));
    });

    testWidgets('password field toggles obscure text on eye icon click', (tester) async {
      await tester.pumpWidget(
        wrap(
          const AppTextField(
            label: 'Password',
            isPassword: true,
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });
  });

  group('43.03 — LoadingView Tests', () {
    testWidgets('renders progress indicator and custom message', (tester) async {
      await tester.pumpWidget(
        wrap(
          const LoadingView(message: 'Loading workspace...'),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading workspace...'), findsOneWidget);
    });
  });

  group('43.04 — ErrorView Tests', () {
    testWidgets('renders error details and retry button triggers callback', (tester) async {
      bool retried = false;
      await tester.pumpWidget(
        wrap(
          ErrorView(
            title: 'Failed to connect',
            message: 'Network unreachable',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Failed to connect'), findsOneWidget);
      expect(find.text('Network unreachable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      expect(retried, isTrue);
    });
  });

  group('43.05 — EmptyView Tests', () {
    testWidgets('renders empty state and action button triggers callback', (tester) async {
      bool actionTapped = false;
      await tester.pumpWidget(
        wrap(
          EmptyView(
            title: 'No tasks found',
            message: 'Create your first task to get started',
            actionLabel: 'Create Task',
            onAction: () => actionTapped = true,
          ),
        ),
      );

      expect(find.text('No tasks found'), findsOneWidget);
      expect(find.text('Create your first task to get started'), findsOneWidget);
      expect(find.text('Create Task'), findsOneWidget);

      await tester.tap(find.text('Create Task'));
      expect(actionTapped, isTrue);
    });
  });

  group('43.06 — ConfirmDeleteDialog Tests', () {
    testWidgets('returns true on confirm and false on cancel', (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await ConfirmDeleteDialog.show(
                  context,
                  title: 'Delete Project',
                  message: 'Are you sure you want to delete this project?',
                );
              },
              child: const Text('Open Dialog'),
            ),
          ),
        ),
      );

      // 1. Open dialog & Cancel
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Project'), findsOneWidget);
      expect(find.text('Are you sure you want to delete this project?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_delete_cancel_button')));
      await tester.pumpAndSettle();

      expect(result, isFalse);

      // 2. Open dialog & Confirm
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm_delete_confirm_button')));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });
  });

  group('43.07 — StatusBadge Tests', () {
    testWidgets('renders task status badge correctly', (tester) async {
      await tester.pumpWidget(
        wrap(
          const StatusBadge.task(status: TaskStatus.inProgress),
        ),
      );

      expect(find.text(TaskStatus.inProgress.label), findsOneWidget);
    });

    testWidgets('renders project status badge correctly', (tester) async {
      await tester.pumpWidget(
        wrap(
          const StatusBadge.project(status: ProjectStatus.active),
        ),
      );

      expect(find.text(ProjectStatus.active.label), findsOneWidget);
    });
  });

  group('43.08 — PriorityBadge Tests', () {
    testWidgets('renders priority badge with icon and label', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PriorityBadge(priority: TaskPriority.urgent),
        ),
      );

      expect(find.text(TaskPriority.urgent.label), findsOneWidget);
      expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
    });
  });

  group('43.09 — UserAvatar Tests', () {
    testWidgets('renders initials for full name and single name', (tester) async {
      await tester.pumpWidget(
        wrap(
          const Column(
            children: [
              UserAvatar(name: 'Sarah Connor'),
              UserAvatar(name: 'Trinity'),
            ],
          ),
        ),
      );

      expect(find.text('SC'), findsOneWidget);
      expect(find.text('T'), findsOneWidget);
    });
  });
}
