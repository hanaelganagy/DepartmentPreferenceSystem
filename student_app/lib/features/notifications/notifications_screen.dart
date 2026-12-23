import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/storage/session_service.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/application/presentation/screens/submitted_application_screen.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';

import 'cubit/notification_cubit.dart';
import 'cubit/notification_state.dart';

import 'widgets/notification_card.dart';

class NotificationsScreen extends StatelessWidget {
  final StudentModel student;
  final HomeCubit homeCubit;
  const NotificationsScreen({
    super.key,
    required this.student,
    required this.homeCubit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final unreadCount = state is NotificationSuccess
            ? state.unreadCount
            : null;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),

          // Shared App Bar
          appBar: DeptPickAppBar(
            hasUnreadNotifications: unreadCount != null && unreadCount > 0,
          ),

          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.primary,

              onRefresh: () {
                return context.read<NotificationCubit>().getNotifications();
              },

              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.all(20),

                children: [
                  // Unread Notifications Badge
                  if (unreadCount != null) ...[
                    Align(
                      alignment: Alignment.centerLeft,

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),

                        decoration: BoxDecoration(
                          color: const Color(0xFFE9EEF9),

                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Text(
                          '$unreadCount UNREAD',

                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),
                  ],

                  // Screen Title
                  const Text(
                    'Notifications',

                    style: TextStyle(
                      color: Color(0xFF20365D),
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Screen Description
                  const Text(
                    'Updates about registration, your application, and allocation.',

                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Loading State
                  if (state is NotificationLoading ||
                      state is NotificationInitial)
                    const Padding(
                      padding: EdgeInsets.all(50),

                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                  // Error State
                  if (state is NotificationError)
                    _buildErrorState(context, state.message),

                  // Success State
                  if (state is NotificationSuccess) ...[
                    // Empty State
                    if (state.notifications.isEmpty)
                      _buildEmptyState()
                    // Notifications List
                    else
                      ...state.notifications.map((notification) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),

                          child: NotificationCard(
                            notification: notification,

                            onTap: () async {
                              final success = await context
                                  .read<NotificationCubit>()
                                  .markAsRead(notification.id);

                              if (!context.mounted) {
                                return;
                              }

                              if (!success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Unable to mark notification as read. Please try again.',
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      }),
                  ],
                ],
              ),
            ),
          ),

          // Shared Bottom Navigation Bar
          bottomNavigationBar: DeptPickBottomNavBar(
            currentIndex: 2,
            onTap: (index) {
              if (index == 0) {
                Navigator.popUntil(context, (route) => route.isFirst);
              } else if (index == 1) {
                _openApplication(context);
              } else if (index == 3) {
                _openProfile(context);
              }
            },
          ),
        );
      },
    );
  }

  // Empty State
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),

      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,

            decoration: const BoxDecoration(
              color: Color(0xFFE9EEF9),
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primary,
              size: 38,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'No notifications yet',

            style: TextStyle(
              color: Color(0xFF20365D),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            "You'll see important updates about your application here.",

            textAlign: TextAlign.center,

            style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  // Error State
  Widget _buildErrorState(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: const Color(0xFFDCE2ED)),
      ),

      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 40),

          const SizedBox(height: 12),

          Text(
            message,
            textAlign: TextAlign.center,

            style: const TextStyle(color: Color(0xFF20365D), fontSize: 13),
          ),

          const SizedBox(height: 18),

          ElevatedButton(
            onPressed: () {
              context.read<NotificationCubit>().getNotifications();
            },

            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Future<void> _openApplication(BuildContext context) async {
    final applicationCubit = context.read<ApplicationCubit>();

    try {
      await applicationCubit.loadApplication();

      if (!context.mounted) return;

      if (applicationCubit.state.application == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No submitted application found.')),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SubmittedApplicationScreen(
            student: student,
            homeCubit: homeCubit,
            notificationCubit: context.read<NotificationCubit>(),
            applicationCubit: applicationCubit,
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load your application. Please try again.'),
        ),
      );
    }
  }

  Future<void> _openProfile(BuildContext context) async {
    final notificationCubit = context.read<NotificationCubit>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (profileContext) => MultiBlocProvider(
          providers: [
            BlocProvider<HomeCubit>.value(value: homeCubit),
            BlocProvider<NotificationCubit>.value(value: notificationCubit),
          ],
          child: ProfileScreen(
            student: student,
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
