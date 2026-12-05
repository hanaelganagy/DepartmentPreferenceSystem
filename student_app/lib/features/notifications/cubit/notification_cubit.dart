import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import '../models/notification_model.dart';
import '../repository/notification_repository.dart';

import 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository repository;

  NotificationCubit(this.repository) : super(NotificationInitial());

  final Set<int> _readingIds = {};

  // Load notifications
  Future<void> getNotifications() async {
    if (isClosed || state is NotificationLoading || _readingIds.isNotEmpty) {
      return;
    }

    emit(NotificationLoading());

    try {
      final notifications = await repository.getNotifications();

      if (isClosed) return;

      emit(NotificationSuccess(notifications));
    } on DioException catch (e) {
      if (isClosed) return;

      if (e.response?.statusCode == 401) {
        emit(
          NotificationError(
            'Your session has expired or is invalid. Please sign in again.',
          ),
        );
      } else {
        emit(
          NotificationError('Unable to load notifications. Please try again.'),
        );
      }
    } catch (e) {
      if (isClosed) return;

      emit(NotificationError('Something went wrong. Please try again.'));
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(int id) async {
    if (isClosed || state is! NotificationSuccess || _readingIds.contains(id)) {
      return false;
    }

    final currentState = state as NotificationSuccess;

    final exists = currentState.notifications.any(
      (notification) => notification.id == id,
    );

    if (!exists) return false;

    final notification = currentState.notifications.firstWhere(
      (notification) => notification.id == id,
    );

    // Already read
    if (notification.isRead) {
      return true;
    }

    _readingIds.add(id);

    try {
      await repository.markAsRead(id);

      if (isClosed) return false;

      final latestState = state;

      if (latestState is! NotificationSuccess) {
        return false;
      }

      final List<NotificationModel> updatedNotifications = latestState
          .notifications
          .map((notification) {
            if (notification.id == id) {
              return notification.copyWith(isRead: true);
            }

            return notification;
          })
          .toList();

      emit(NotificationSuccess(updatedNotifications));

      return true;
    } catch (e) {
      return false;
    } finally {
      _readingIds.remove(id);
    }
  }
}
