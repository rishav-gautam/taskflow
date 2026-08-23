import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/data/models/models.dart';
import 'package:taskflow/data/repositories/notification_repository_impl.dart';
import 'package:taskflow/domain/entities/entities.dart' as domain;
import 'package:taskflow/domain/repositories/auth_repository.dart';
import 'package:taskflow/domain/repositories/notification_repository.dart';
import 'package:taskflow/domain/repositories/project_repository.dart';
import 'package:taskflow/domain/repositories/task_repository.dart';
import 'package:taskflow/features/notifications/presentation/notification_list_screen.dart';
import 'package:taskflow/features/notifications/state/notification_notifier.dart';
import 'package:taskflow/features/notifications/state/notification_state.dart';

class MockMockDataSource extends Mock implements MockDataSource {}
class MockAuthRepository extends Mock implements AuthRepository {}
class MockSecureStorage extends Mock implements SecureStorage {}
class MockNotificationRepository extends Mock implements NotificationRepository {}
class MockProjectRepository extends Mock implements ProjectRepository {}
class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockMockDataSource mockDataSource;
  late MockAuthRepository mockAuthRepository;
  late MockSecureStorage mockSecureStorage;
  late NotificationRepositoryImpl repository;

  final now = DateTime.now();

  final testNotificationModels = [
    NotificationModel(
      id: 'notif_1',
      userId: 'user_1',
      taskId: 'task_100',
      message: 'You have been assigned to Task 100',
      read: false,
      createdAt: now.subtract(const Duration(minutes: 10)),
    ),
    NotificationModel(
      id: 'notif_2',
      userId: 'user_1',
      taskId: 'task_200',
      message: 'You have been assigned to Task 200',
      read: true,
      createdAt: now.subtract(const Duration(hours: 1)),
    ),
    NotificationModel(
      id: 'notif_3',
      userId: 'user_2',
      taskId: 'task_300',
      message: 'User 2 notification',
      read: false,
      createdAt: now.subtract(const Duration(hours: 2)),
    ),
  ];

  final domainNotifications = [
    domain.Notification(
      id: 'notif_1',
      userId: 'user_1',
      taskId: 'task_100',
      message: 'You have been assigned to Task 100',
      read: false,
      createdAt: now.subtract(const Duration(minutes: 10)),
    ),
    domain.Notification(
      id: 'notif_2',
      userId: 'user_1',
      taskId: 'task_200',
      message: 'You have been assigned to Task 200',
      read: true,
      createdAt: now.subtract(const Duration(hours: 1)),
    ),
  ];

  setUp(() {
    mockDataSource = MockMockDataSource();
    mockAuthRepository = MockAuthRepository();
    mockSecureStorage = MockSecureStorage();

    when(() => mockAuthRepository.ensureValidToken()).thenAnswer((_) async {});
    when(() => mockDataSource.getNotifications()).thenAnswer((_) async => testNotificationModels);
    when(() => mockSecureStorage.getSessionMetadata()).thenAnswer(
      (_) async => {
        'user_id': 'user_1',
        'org_id': 'org_1',
        'role': 'admin',
      },
    );

    repository = NotificationRepositoryImpl(mockDataSource, mockAuthRepository);
  });

  group('41.01 & 41.03 — NotificationRepository Tests', () {
    test('getNotifications returns only notifications for requested user_id', () async {
      final list = await repository.getNotifications('user_1');
      expect(list.length, equals(2));
      expect(list.every((n) => n.userId == 'user_1'), isTrue);
      expect(list.first.id, equals('notif_1'));
    });

    test('markAsRead updates notification state in data source', () async {
      final updatedModel = testNotificationModels[0].copyWith(read: true);
      when(() => mockDataSource.markNotificationAsRead('notif_1'))
          .thenAnswer((_) async => updatedModel);

      final result = await repository.markAsRead('notif_1');
      expect(result.id, equals('notif_1'));
      expect(result.read, isTrue);
      verify(() => mockDataSource.markNotificationAsRead('notif_1')).called(1);
    });

    test('markAllAsRead calls data source for user', () async {
      when(() => mockDataSource.markAllNotificationsAsRead('user_1')).thenAnswer((_) async {});

      await repository.markAllAsRead('user_1');
      verify(() => mockDataSource.markAllNotificationsAsRead('user_1')).called(1);
    });
  });

  group('41.02 & 41.05 — NotificationNotifier Tests', () {
    test('loadNotifications sets unreadCount and sorted notifications', () async {
      final mockRepo = MockNotificationRepository();
      when(() => mockRepo.getNotifications('user_1')).thenAnswer((_) async => domainNotifications);

      final notifier = NotificationNotifier(
        notificationRepository: mockRepo,
        secureStorage: mockSecureStorage,
      );

      await notifier.loadNotifications();

      expect(notifier.state, isA<NotificationStateSuccess>());
      final success = notifier.state as NotificationStateSuccess;
      expect(success.notifications.length, equals(2));
      expect(success.unreadCount, equals(1)); // notif_1 is unread
    });

    test('markAllAsRead resets unreadCount to 0', () async {
      final mockRepo = MockNotificationRepository();
      when(() => mockRepo.getNotifications('user_1')).thenAnswer((_) async => domainNotifications);
      when(() => mockRepo.markAllAsRead('user_1')).thenAnswer((_) async {});

      final notifier = NotificationNotifier(
        notificationRepository: mockRepo,
        secureStorage: mockSecureStorage,
      );

      await notifier.loadNotifications();
      await notifier.markAllAsRead();

      expect(notifier.state, isA<NotificationStateSuccess>());
      final success = notifier.state as NotificationStateSuccess;
      expect(success.unreadCount, equals(0));
      expect(success.notifications.every((n) => n.read), isTrue);
    });
  });

  group('41.04, 41.06, 41.07 — NotificationListScreen Widget Tests', () {
    late MockNotificationRepository mockNotifRepo;
    late MockProjectRepository mockProjRepo;
    late MockTaskRepository mockTaskRepo;

    setUp(() {
      mockNotifRepo = MockNotificationRepository();
      mockProjRepo = MockProjectRepository();
      mockTaskRepo = MockTaskRepository();

      when(() => mockNotifRepo.getNotifications('user_1')).thenAnswer((_) async => domainNotifications);
      when(() => mockNotifRepo.markAsRead(any())).thenAnswer((inv) async {
        final id = inv.positionalArguments[0] as String;
        return domainNotifications.firstWhere((n) => n.id == id).copyWith(read: true);
      });
      when(() => mockNotifRepo.markAllAsRead('user_1')).thenAnswer((_) async {});
    });

    void setLargeViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Widget buildScreen(ProviderContainer container) {
      return UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: NotificationListScreen(),
        ),
      );
    }

    testWidgets('renders notification items with unread indicators and mark all button', (tester) async {
      setLargeViewport(tester);

      final container = ProviderContainer(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(mockNotifRepo),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
      expect(find.text('You have been assigned to Task 100'), findsOneWidget);
      expect(find.text('You have been assigned to Task 200'), findsOneWidget);
    });

    testWidgets('41.07 — tapping notification with missing task shows snackbar', (tester) async {
      setLargeViewport(tester);

      when(() => mockProjRepo.getProjects('org_1')).thenAnswer((_) async => []);

      final container = ProviderContainer(
        overrides: [
          notificationRepositoryProvider.overrideWithValue(mockNotifRepo),
          secureStorageProvider.overrideWithValue(mockSecureStorage),
          projectRepositoryProvider.overrideWithValue(mockProjRepo),
          taskRepositoryProvider.overrideWithValue(mockTaskRepo),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(buildScreen(container));
      await tester.pumpAndSettle();

      await tester.tap(find.text('You have been assigned to Task 100'));
      await tester.pumpAndSettle();

      verify(() => mockNotifRepo.markAsRead('notif_1')).called(1);
      expect(find.text('This task is no longer available or has been deleted.'), findsOneWidget);
    });
  });
}
