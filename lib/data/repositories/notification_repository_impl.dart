import '../../domain/entities/entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/mock_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final MockDataSource _dataSource;
  final AuthRepository _authRepository;

  NotificationRepositoryImpl(this._dataSource, this._authRepository);

  @override
  Future<List<Notification>> getUserNotifications(String userId) async {
    await _authRepository.ensureValidToken();
    final notifModels = await _dataSource.getNotifications();
    return notifModels
        .where((n) => n.userId == userId)
        .map((n) => n.toDomain())
        .toList();
  }

  @override
  Future<void> markNotificationAsRead(String id) async {
    await _authRepository.ensureValidToken();
    // Since notifications are read-only in the mock schema, this simulates success.
  }
}
