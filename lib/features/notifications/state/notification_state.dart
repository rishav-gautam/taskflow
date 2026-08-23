import '../../../domain/entities/entities.dart';

sealed class NotificationState {
  const NotificationState();

  const factory NotificationState.initial() = NotificationStateInitial;
  const factory NotificationState.loading() = NotificationStateLoading;
  const factory NotificationState.success({
    required List<Notification> notifications,
    required int unreadCount,
  }) = NotificationStateSuccess;
  const factory NotificationState.error(String message) = NotificationStateError;
}

final class NotificationStateInitial extends NotificationState {
  const NotificationStateInitial();
}

final class NotificationStateLoading extends NotificationState {
  const NotificationStateLoading();
}

final class NotificationStateSuccess extends NotificationState {
  final List<Notification> notifications;
  final int unreadCount;

  const NotificationStateSuccess({
    required this.notifications,
    required this.unreadCount,
  });
}

final class NotificationStateError extends NotificationState {
  final String message;
  const NotificationStateError(this.message);
}
