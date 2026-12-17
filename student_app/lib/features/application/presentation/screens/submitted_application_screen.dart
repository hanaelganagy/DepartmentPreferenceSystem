import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/storage/session_service.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/edit_preferences/presentation/screens/edit_preferences_screen.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';

import '../cubit/application_cubit.dart';
import '../cubit/application_state.dart';
import '../widgets/application_status_card.dart';
import '../widgets/application_dates_card.dart';
import '../widgets/submitted_preferences_card.dart';

class SubmittedApplicationScreen extends StatelessWidget {
  final VoidCallback? onNotificationTap;
  final ValueChanged<int>? onBottomNavTap;
  final VoidCallback? onEditPreferences;
  final StudentModel student;
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;
  final ApplicationCubit applicationCubit;

  const SubmittedApplicationScreen({
    super.key,
    this.onNotificationTap,
    this.onBottomNavTap,
    this.onEditPreferences,
    required this.student,
    required this.homeCubit,
    required this.notificationCubit,
    required this.applicationCubit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: applicationCubit,
      child: _SubmittedApplicationView(
        onNotificationTap: onNotificationTap,
        onBottomNavTap: onBottomNavTap,
        onEditPreferences: onEditPreferences,
        student: student,
        homeCubit: homeCubit,
        notificationCubit: notificationCubit,
        applicationCubit: applicationCubit,
      ),
    );
  }
}

class _SubmittedApplicationView extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final ValueChanged<int>? onBottomNavTap;
  final VoidCallback? onEditPreferences;
  final StudentModel student;
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;
  final ApplicationCubit applicationCubit;

  const _SubmittedApplicationView({
    this.onNotificationTap,
    this.onBottomNavTap,
    this.onEditPreferences,
    required this.student,
    required this.homeCubit,
    required this.notificationCubit,
    required this.applicationCubit,
  });

  @override
  State<_SubmittedApplicationView> createState() =>
      _SubmittedApplicationViewState();
}

class _SubmittedApplicationViewState extends State<_SubmittedApplicationView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _openEditPreferences() async {
    final applicationCubit = widget.applicationCubit;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: applicationCubit,
          child: EditPreferencesScreen(
            student: widget.student,
            homeCubit: widget.homeCubit,
            notificationCubit: widget.notificationCubit,
            applicationCubit: applicationCubit,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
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
      body: BlocBuilder<ApplicationCubit, ApplicationState>(
        builder: (context, state) {
          if (state.status == ApplicationStatus.loading ||
              state.status == ApplicationStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state.status == ApplicationStatus.failure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Something went wrong.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<ApplicationCubit>().loadApplication();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final application = state.application;
          final registration = state.registrationStatus;

          if (application == null) {
            return const Center(
              child: Text('Application data is not available.'),
            );
          }

          final submittedAt = application.submittedAt;
          final editDeadline = application.editDeadline;

          final registrationClosesAt =
              application.registrationClosesAt ?? registration?.closesAt;

          final now = DateTime.now();

          final remainingTime = registrationClosesAt == null
              ? Duration.zero
              : registrationClosesAt.difference(now);

          final isUpdateWindowOpen =
              registration?.isOpen == true &&
              editDeadline != null &&
              now.isBefore(editDeadline);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.arrow_back,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Back',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0FA),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'APPLICATION #${application.applicationReference ?? '--'}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                const Text(
                  'Submitted application',
                  style: TextStyle(
                    color: Color(0xFF26344A),
                    fontSize: 23,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'This is the active preference list currently considered for allocation.',
                  style: TextStyle(color: Color(0xFF7F8794), fontSize: 11),
                ),

                const SizedBox(height: 18),

                ApplicationStatusCard(
                  remainingTime: remainingTime.isNegative
                      ? Duration.zero
                      : remainingTime,
                  isUpdateWindowOpen: isUpdateWindowOpen,
                ),

                const SizedBox(height: 12),

                ApplicationDatesCard(
                  submittedAt: submittedAt,
                  updateDeadline: editDeadline,
                  registrationClosesAt: registrationClosesAt,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Active preference list',
                  style: TextStyle(
                    color: Color(0xFF26344A),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 12),

                SubmittedPreferencesCard(preferences: application.preferences),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: isUpdateWindowOpen ? _openEditPreferences : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: Colors.grey.shade400,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Edit preferences',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 12),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: DeptPickBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 2) {
            _openNotifications(context);
          } else if (index == 3) {
            _openProfile();
          }
        },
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

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (profileContext) => MultiBlocProvider(
          providers: [
            BlocProvider<HomeCubit>.value(value: widget.homeCubit),
            BlocProvider<NotificationCubit>.value(
              value: widget.notificationCubit,
            ),
          ],
          child: ProfileScreen(
            student: widget.student,
            onSignOut: () async => _signOut(profileContext),
          ),
        ),
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    await SessionService.logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => SplashScreen()),
      (route) => false,
    );
  }
}
