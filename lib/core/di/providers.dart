import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/local_cache_data_source.dart';
import '../../data/datasources/mock_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';
import '../../domain/repositories/repositories.dart';

final mockDataSourceProvider = Provider<MockDataSource>((ref) {
  return MockDataSourceImpl();
});

final cacheDataSourceProvider = Provider<LocalCacheDataSource>((ref) {
  return LocalCacheDataSourceImpl();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  return AuthRepositoryImpl(dataSource);
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  return ProjectRepositoryImpl(dataSource);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  return TaskRepositoryImpl(dataSource);
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  return UserRepositoryImpl(dataSource);
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dataSource = ref.watch(mockDataSourceProvider);
  return NotificationRepositoryImpl(dataSource);
});
