import '../entities/entities.dart';

abstract interface class NotificationRepository {
  Future<List<Notification>> getNotifications(String userId);
  Future<List<Notification>> getUserNotifications(String userId);
  Future<Notification> markAsRead(String id);
  Future<Notification> markNotificationAsRead(String id);
  Future<void> markAllAsRead(String userId);
}
