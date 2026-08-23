import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/providers.dart';
import '../../../data/datasources/secure_storage.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/repositories/notification_repository.dart';
import 'notification_state.dart';

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationRepository _notificationRepository;
  final SecureStorage _secureStorage;

  NotificationNotifier({
    required NotificationRepository notificationRepository,
    required SecureStorage secureStorage,
  })  : _notificationRepository = notificationRepository,
        _secureStorage = secureStorage,
        super(const NotificationState.initial());

  Future<void> loadNotifications() async {
    state = const NotificationState.loading();
    await _fetchNotifications();
  }

  Future<void> refresh() async {
    await _fetchNotifications();
  }

  Future<void> markAsRead(String id) async {
    try {
      final updated = await _notificationRepository.markAsRead(id);
      final current = state;
      if (current is NotificationStateSuccess) {
        final updatedList = current.notifications.map((n) {
          return n.id == id ? updated : n;
        }).toList();
        final unreadCount = updatedList.where((n) => !n.read).length;
        state = NotificationState.success(
          notifications: updatedList,
          unreadCount: unreadCount,
        );
      }
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    try {
      final session = await _secureStorage.getSessionMetadata();
      final userId = session?['user_id'] ?? '';
      await _notificationRepository.markAllAsRead(userId);

      final current = state;
      if (current is NotificationStateSuccess) {
        final updatedList = current.notifications.map((n) {
          return n.copyWith(read: true);
        }).toList();
        state = NotificationState.success(
          notifications: updatedList,
          unreadCount: 0,
        );
      }
    } catch (_) {}
  }

  Future<void> _fetchNotifications() async {
    try {
      final session = await _secureStorage.getSessionMetadata();
      final userId = session?['user_id'] ?? '';

      final notifications = await _notificationRepository.getNotifications(userId);
      final unreadCount = notifications.where((n) => !n.read).length;

      state = NotificationState.success(
        notifications: notifications,
        unreadCount: unreadCount,
      );
    } catch (e) {
      state = NotificationState.error(e.toString());
    }
  }
}

final notificationNotifierProvider =
    StateNotifierProvider.autoDispose<NotificationNotifier, NotificationState>((ref) {
  final repo = ref.watch(notificationRepositoryProvider);
  final secureStorage = ref.watch(secureStorageProvider);

  final notifier = NotificationNotifier(
    notificationRepository: repo,
    secureStorage: secureStorage,
  );
  notifier.loadNotifications();
  return notifier;
});
