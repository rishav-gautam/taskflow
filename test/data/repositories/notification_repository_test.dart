import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/repositories/notification_repository_impl.dart';

import 'package:mocktail/mocktail.dart';
import 'package:taskflow/domain/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockDataSourceImpl dataSource;
  late MockAuthRepository mockAuthRepository;
  late NotificationRepositoryImpl notificationRepository;
  late String rawJson;

  setUpAll(() {
    rawJson = File('mock-data.json').readAsStringSync();
  });

  setUp(() async {
    dataSource = MockDataSourceImpl(
      rawJsonData: rawJson,
      enableDelay: false,
    );
    await dataSource.initialize();
    mockAuthRepository = MockAuthRepository();
    when(() => mockAuthRepository.ensureValidToken()).thenAnswer((_) async => {});
    notificationRepository = NotificationRepositoryImpl(dataSource, mockAuthRepository);
  });

  group('NotificationRepositoryImpl tests', () {
    test('getUserNotifications returns scoped user notifications', () async {
      // user_002 has 1 notification in mock data
      final notifs = await notificationRepository.getUserNotifications('user_002');
      expect(notifs.length, equals(1));
      expect(notifs.first.message, contains('Fix broken contact form'));
    });

    test('markNotificationAsRead completes successfully', () async {
      await expectLater(
        notificationRepository.markNotificationAsRead('notif_4001'),
        completes,
      );
    });
  });
}
