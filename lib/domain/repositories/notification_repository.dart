import '../entities/entities.dart';

abstract interface class NotificationRepository {
  Future<List<Notification>> getUserNotifications(String userId);
  Future<void> markNotificationAsRead(String id);
}
