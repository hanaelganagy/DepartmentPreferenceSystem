import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/features/application/presentation/screens/submitted_application_screen.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';

class SubmissionSuccessScreen extends StatefulWidget {
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;
  final StudentModel student;
  final DateTime? registrationClosesAt;
  final String? applicationReference;
  final DateTime? submittedAt;

  const SubmissionSuccessScreen({
    super.key,
    required this.homeCubit,
    required this.notificationCubit,
    this.applicationReference,
    this.submittedAt,
    required this.student,
    this.registrationClosesAt,
  });

  @override
  State<SubmissionSuccessScreen> createState() =>
      _SubmissionSuccessScreenState();
}

class _SubmissionSuccessScreenState extends State<SubmissionSuccessScreen> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();

    final deadline = widget.registrationClosesAt;

    if (deadline != null) {
      _updateRemainingTime(deadline);

      _timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _updateRemainingTime(deadline),
      );
    }
  }

  void _updateRemainingTime(DateTime deadline) {
    final remaining = deadline.difference(DateTime.now());

    if (!mounted) return;

    setState(() {
      _remainingTime = remaining.isNegative ? Duration.zero : remaining;
    });

    if (_remainingTime == Duration.zero) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  String _formatSubmittedDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${months[date.month - 1]} ${date.day}, '
        '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // App Bar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),

        child: BlocBuilder<NotificationCubit, NotificationState>(
          bloc: widget.notificationCubit,
          builder: (context, state) {
            final hasUnread =
                state is NotificationSuccess && state.hasUnreadNotifications;

            return DeptPickAppBar(
              hasUnreadNotifications: hasUnread,

              onNotificationTap: () {
                _openNotifications(context);
              },
            );
          },
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            children: [
              const SizedBox(height: 8),

              // Success Icon
              Container(
                width: 82,
                height: 82,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F7F0),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Color(0xFF21865F),
                    size: 42,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Submitted Label
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F7F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'SUBMITTED',
                  style: TextStyle(
                    color: AppColors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Title
              const Text(
                'Preferences submitted \nsuccessfully',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF20365D),
                  fontSize: 23,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              // Description
              const Text(
                'Your application has been received and will be '
                'considered after registration closes.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF778398),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              // Application Details
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E8EF)),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      'Application reference',
                      widget.applicationReference ?? 'Not available',
                    ),

                    const Divider(height: 1, color: Color(0xFFE8E9EC)),

                    _buildDetailRow(
                      'Submitted',
                      widget.submittedAt != null
                          ? _formatSubmittedDate(widget.submittedAt!)
                          : 'Not available',
                    ),

                    const Divider(height: 1, color: Color(0xFFE8E9EC)),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Status',
                              style: TextStyle(
                                color: Color(0xFF778398),
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF21865F),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Active',
                                style: TextStyle(
                                  color: Color(0xFF20365D),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Edit Window
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  border: Border.all(color: AppColors.cream),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      color: Color.fromARGB(255, 130, 101, 29),
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Batch closing countdown',
                            style: TextStyle(
                              color: Color.fromARGB(255, 130, 101, 29),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.registrationClosesAt == null
                                ? 'Batch closing date will be available soon.'
                                : _remainingTime == Duration.zero
                                ? 'Registration period has ended.'
                                : '${_formatTime(_remainingTime)} remaining until batch closes',
                            style: const TextStyle(
                              color: Color(0xFF927B48),
                              fontSize: 10,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // View Application Details Button
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubmittedApplicationScreen(
                          student: widget.student,
                          homeCubit: widget.homeCubit,
                          notificationCubit: widget.notificationCubit,
                          onNotificationTap: () {
                            _openNotifications(context);
                          },
                        ),
                      ),
                    );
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
                    'View application details',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Back to Home Button
              SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: Color(0xFFD7DCE5)),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF778398), fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Color(0xFF20365D),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openNotifications(BuildContext context) async {
    widget.notificationCubit.getNotifications();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: widget.notificationCubit,
          child: const NotificationsScreen(),
        ),
      ),
    );
  }
}
