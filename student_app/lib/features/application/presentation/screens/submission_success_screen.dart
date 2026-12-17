import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/features/application/data/models/application_model.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/application/presentation/cubit/application_state.dart';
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
  final ApplicationModel applicationData;
  final bool wasUpdated;

  const SubmissionSuccessScreen({
    super.key,
    required this.homeCubit,
    required this.notificationCubit,
    required this.student,
    required this.applicationData,
    this.wasUpdated = false,
  });

  @override
  State<SubmissionSuccessScreen> createState() =>
      _SubmissionSuccessScreenState();
}

class _SubmissionSuccessScreenState extends State<SubmissionSuccessScreen> {
  late ApplicationModel _applicationData;
  late bool _wasUpdated;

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
        '${date.year} ${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  @override
  void initState() {
    super.initState();
    _applicationData = widget.applicationData;
    _wasUpdated = widget.wasUpdated;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApplicationCubit, ApplicationState>(
      builder: (context, state) {
        final application = _applicationData;
        final hasEditDeadline = state.hasEditDeadline;
        final canEdit = hasEditDeadline && !state.editPeriodEnded;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),

          // App Bar
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(80),

            child: BlocBuilder<NotificationCubit, NotificationState>(
              bloc: widget.notificationCubit,
              builder: (context, state) {
                final hasUnread =
                    state is NotificationSuccess &&
                    state.hasUnreadNotifications;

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
                    child: Text(
                      _wasUpdated ? 'UPDATED' : 'SUBMITTED',
                      style: const TextStyle(
                        color: AppColors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Title
                  Text(
                    _wasUpdated
                        ? 'Preferences updated \nsuccessfully'
                        : 'Preferences submitted \nsuccessfully',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF20365D),
                      fontSize: 23,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Description
                  Text(
                    _wasUpdated
                        ? 'Your updated preferences have been saved and are now active.'
                        : 'Your application has been received and will be considered after registration closes.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
                          application.applicationReference ?? 'Not available',
                        ),

                        const Divider(height: 1, color: Color(0xFFE8E9EC)),

                        _buildDetailRow(
                          'Submitted',
                          application.submittedAt != null
                              ? _formatSubmittedDate(application.submittedAt!)
                              : 'Not available',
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
                              Text(
                                'You can edit your preferences for ${state.editDurationText}.',
                                style: TextStyle(
                                  color: Color.fromARGB(255, 130, 101, 29),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                !hasEditDeadline
                                    ? 'Edit deadline is not available.'
                                    : canEdit
                                    ? '${context.read<ApplicationCubit>().formatRemainingTime(state.remainingTime)} remaining'
                                    : 'Editing period has ended.',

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
                      onPressed: () async {
                        final applicationCubit = context
                            .read<ApplicationCubit>();

                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SubmittedApplicationScreen(
                              student: widget.student,
                              homeCubit: widget.homeCubit,
                              notificationCubit: widget.notificationCubit,
                              applicationCubit: applicationCubit,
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
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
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
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
        child: NotificationsScreen(
          student: widget.student,
          homeCubit: widget.homeCubit,
        ),
      ),
    ),
  );
}
}
