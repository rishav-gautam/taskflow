import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskflow/core/di/providers.dart';
import 'package:taskflow/data/datasources/local_cache_data_source.dart';
import 'package:taskflow/data/datasources/mock_data_source.dart';
import 'package:taskflow/data/datasources/secure_storage.dart';
import 'package:taskflow/data/repositories/auth_repository_impl.dart';
import 'package:taskflow/data/repositories/notification_repository_impl.dart';
import 'package:taskflow/data/repositories/project_repository_impl.dart';
import 'package:taskflow/data/repositories/task_repository_impl.dart';
import 'package:taskflow/data/repositories/user_repository_impl.dart';
import 'package:taskflow/domain/repositories/repositories.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('Riverpod Dependency Injection Providers', () {
    test('providers resolve to correct default implementations', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(mockDataSourceProvider), isA<MockDataSourceImpl>());
      expect(container.read(cacheDataSourceProvider), isA<LocalCacheDataSourceImpl>());
      expect(container.read(secureStorageProvider), isA<SecureStorageImpl>());
      expect(container.read(authRepositoryProvider), isA<AuthRepositoryImpl>());
      expect(container.read(projectRepositoryProvider), isA<ProjectRepositoryImpl>());
      expect(container.read(taskRepositoryProvider), isA<TaskRepositoryImpl>());
      expect(container.read(userRepositoryProvider), isA<UserRepositoryImpl>());
      expect(container.read(notificationRepositoryProvider), isA<NotificationRepositoryImpl>());
    });

    test('supports provider overrides for testing', () {
      final mockAuthRepo = MockAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepo),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(authRepositoryProvider), equals(mockAuthRepo));
      expect(container.read(authRepositoryProvider), isNot(isA<AuthRepositoryImpl>()));
    });
  });
}
