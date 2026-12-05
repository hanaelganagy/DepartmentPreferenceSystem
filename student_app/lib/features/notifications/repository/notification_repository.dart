import 'package:student_app/core/networking/apiservice.dart';

import '../models/notification_model.dart';

class NotificationRepository {
  final ApiService apiService;

  NotificationRepository(this.apiService);

  // Get all student notifications
  Future<List<NotificationModel>> getNotifications() async {
    final response = await apiService.get('Notifications', requiresAuth: true);

    final notifications = (response as List)
        .map((item) => NotificationModel.fromJson(item as Map<String, dynamic>))
        .toList();

    // Sort newest notifications first
    notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return notifications;
  }

  // Mark notification as read
  Future<void> markAsRead(int id) async {
    await apiService.put('Notifications/$id/read', requiresAuth: true);
  }
}
