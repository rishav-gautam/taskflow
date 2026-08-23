import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/mock_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final MockDataSource _dataSource;
  final AuthRepository? _authRepository;

  NotificationRepositoryImpl(this._dataSource, [this._authRepository]);

  @override
  Future<List<Notification>> getNotifications(String userId) async {
    await _authRepository?.ensureValidToken();
    final models = await _dataSource.getNotifications();
    final userNotifications = models.where((n) => n.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return userNotifications.map((m) => m.toDomain()).toList();
  }

  @override
  Future<List<Notification>> getUserNotifications(String userId) => getNotifications(userId);

  @override
  Future<Notification> markAsRead(String id) async {
    await _authRepository?.ensureValidToken();
    final model = await _dataSource.markNotificationAsRead(id);
    return model.toDomain();
  }

  @override
  Future<Notification> markNotificationAsRead(String id) => markAsRead(id);

  @override
  Future<void> markAllAsRead(String userId) async {
    await _authRepository?.ensureValidToken();
    await _dataSource.markAllNotificationsAsRead(userId);
  }
}
