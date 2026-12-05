import '../models/notification_model.dart';

abstract class NotificationState {}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationSuccess extends NotificationState {
  final List<NotificationModel> notifications;

  NotificationSuccess(this.notifications);

  int get unreadCount {
    return notifications.where((notification) => !notification.isRead).length;
  }

  bool get hasUnreadNotifications {
    return unreadCount > 0;
  }
}

class NotificationError extends NotificationState {
  final String message;

  NotificationError(this.message);
}
