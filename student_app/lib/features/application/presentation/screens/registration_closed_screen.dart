import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/theme/app_colors.dart';

import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';

class RegistrationClosedScreen extends StatelessWidget {
  final String? closesAt;
  final NotificationCubit notificationCubit;
  final StudentModel student;
  final HomeCubit homeCubit;

  const RegistrationClosedScreen({
    super.key,
    required this.notificationCubit,
    this.closesAt,
    required this.student,
    required this.homeCubit,
  });

  String _formatClosingDate(BuildContext context) {
    final date = DateTime.tryParse(closesAt ?? '');

    if (date == null) return 'Registration period has ended';

    final localDate = date.toLocal();

    final formattedDate = MaterialLocalizations.of(
      context,
    ).formatMediumDate(localDate);

    final formattedTime = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(localDate));

    return 'Closed on $formattedDate at $formattedTime';
  }

  void _openNotifications(BuildContext context) {
    notificationCubit.getNotifications();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: notificationCubit,
          child: NotificationsScreen(student: student, homeCubit: homeCubit),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: BlocBuilder<NotificationCubit, NotificationState>(
          bloc: notificationCubit,
          builder: (context, state) {
            final hasUnread =
                state is NotificationSuccess && state.hasUnreadNotifications;

            return DeptPickAppBar(
              hasUnreadNotifications: hasUnread,
              onNotificationTap: () => _openNotifications(context),
            );
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 68),

              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF5DF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.access_time_rounded,
                  color: Color(0xFFB17A16),
                  size: 38,
                ),
              ),

              const SizedBox(height: 26),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5DF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'REGISTRATION CLOSED',
                  style: TextStyle(
                    color: Color(0xFF98701F),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'The registration period has ended',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF20365D),
                  fontSize: 21,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'New submissions are no longer accepted. '
                'Please wait for the next registration period.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF858B96),
                  fontSize: 11,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 22),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F7FA),
                  border: Border.all(color: const Color(0xFFE1E5EC)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Color(0xFF687386),
                      size: 17,
                    ),
                    const SizedBox(width: 9),
                    Flexible(
                      child: Text(
                        _formatClosingDate(context),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF687386),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Back to Home Button
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Back to home',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
