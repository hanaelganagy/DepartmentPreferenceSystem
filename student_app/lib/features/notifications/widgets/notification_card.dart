import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';

import '../models/notification_model.dart';

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;

  const NotificationCard({super.key, required this.notification, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    return Material(
      color: isUnread ? const Color(0xFFEDF2FC) : Colors.white,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isUnread ? const Color(0xFFBCC9E2) : const Color(0xFFDCE2ED),
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: isUnread ? onTap : null,

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Notification Icon
              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: isUnread
                      ? const Color(0xFFDCE5F5)
                      : const Color(0xFFF0F2F6),

                  borderRadius: BorderRadius.circular(12),
                ),

                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              // Notification Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    // Title
                    Text(
                      notification.title,

                      style: TextStyle(
                        color: const Color(0xFF20365D),
                        fontSize: 14,

                        fontWeight: isUnread
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Body
                    Text(
                      notification.body,

                      style: const TextStyle(
                        color: Color(0xFF66758C),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Created Date
                    Text(
                      _formatDate(notification.createdAt),

                      style: const TextStyle(
                        color: Color(0xFF8995AA),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              // Unread Indicator
              if (isUnread) ...[
                const SizedBox(width: 10),

                Container(
                  margin: const EdgeInsets.only(top: 5),
                  width: 8,
                  height: 8,

                  decoration: const BoxDecoration(
                    color: AppColors.pink,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }
}
