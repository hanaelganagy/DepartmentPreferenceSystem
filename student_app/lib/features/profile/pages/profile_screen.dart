import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/application/presentation/screens/submitted_application_screen.dart';

import 'package:student_app/features/auth/models/student_model.dart';

import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/home/cubit/home_state.dart';
import 'package:student_app/features/home/models/application_status.dart';
import 'package:student_app/features/home/widgets/application_progress_card.dart';

import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/profile/pages/academic_details_screen.dart';
import 'package:student_app/features/profile/pages/faq_screen.dart';
import 'package:student_app/features/profile/profile_header.dart';
import 'package:student_app/features/profile/widgets/profile_menu_item.dart';

class ProfileScreen extends StatelessWidget {
  final StudentModel student;
  final Future<void> Function() onSignOut;

  const ProfileScreen({
    super.key,
    required this.student,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // Shared App Bar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),

        child: BlocBuilder<NotificationCubit, NotificationState>(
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
        child: RefreshIndicator(
          color: AppColors.primary,

          onRefresh: () async {
            await Future.wait([
              context.read<HomeCubit>().getHomeData(),
              context.read<NotificationCubit>().getNotifications(),
            ]);
          },

          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),

            padding: const EdgeInsets.all(20),

            child: Column(
              children: [
                const SizedBox(height: 12),

                // Student Profile Header
                ProfileHeader(student: student),

                const SizedBox(height: 28),

                // Profile Menu
                Container(
                  width: double.infinity,

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),

                    border: Border.all(color: const Color(0xFFDCE2ED)),
                  ),

                  clipBehavior: Clip.antiAlias,

                  child: Column(
                    children: [
                      // Academic Profile
                      ProfileMenuItem(
                        icon: Icons.person_outline_rounded,
                        title: 'Academic profile',

                        subtitle: 'View your verified university record',

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  AcademicDetailsScreen(student: student),
                            ),
                          );
                        },
                      ),

                      const Divider(height: 1, color: Color(0xFFDCE2ED)),

                      // Application Status
                      BlocBuilder<HomeCubit, HomeState>(
                        builder: (context, state) {
                          return ProfileMenuItem(
                            icon: Icons.description_outlined,
                            title: 'Application status',

                            subtitle: _getApplicationSubtitle(state),

                            onTap: () {
                              _showApplicationStatus(context);
                            },
                          );
                        },
                      ),

                      const Divider(height: 1, color: Color(0xFFDCE2ED)),

                      // Frequently Asked Questions
                      ProfileMenuItem(
                        icon: Icons.menu_book_outlined,

                        title: 'Frequently asked questions',

                        subtitle: 'Learn how registration works',

                        onTap: () {
                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => const FaqScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Sign Out Button
                SizedBox(
                  width: double.infinity,
                  height: 48,

                  child: OutlinedButton(
                    onPressed: () {
                      _confirmSignOut(context);
                    },

                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFF8F9),

                      foregroundColor: const Color(0xFFB45365),

                      side: const BorderSide(color: Color(0xFFEBC0CA)),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: const Text(
                      'Sign out',

                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),

      // Shared Bottom Navigation Bar
      bottomNavigationBar: DeptPickBottomNavBar(
        currentIndex: 3,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 1) {
            _openApplication(context);
          } else if (index == 2) {
            _openNotifications(context);
          }
        },
      ),
    );
  }

  // Application Status Subtitle
  String _getApplicationSubtitle(HomeState state) {
    if (state is HomeLoading || state is HomeInitial) {
      return 'Loading application status...';
    }

    if (state is HomeSuccess) {
      switch (state.applicationStatus) {
        case ApplicationStatus.notStarted:
          return 'Not started';

        case ApplicationStatus.draftSaved:
          return 'Draft saved';

        case ApplicationStatus.submitted:
          return 'Application submitted';

        case null:
          return 'Unable to load application status';
      }
    }

    return 'Unable to load application status';
  }

  // Show Application Progress
  void _showApplicationStatus(BuildContext context) {
    final homeCubit = context.read<HomeCubit>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,

      backgroundColor: const Color(0xFFF5F6FA),

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (_) {
        return BlocProvider.value(
          value: homeCubit,

          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Container(
                        width: 40,
                        height: 4,

                        decoration: BoxDecoration(
                          color: const Color(0xFFBCC9DF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      const SizedBox(height: 24),

                      if (state is HomeLoading || state is HomeInitial)
                        const Padding(
                          padding: EdgeInsets.all(30),

                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      else if (state is HomeSuccess &&
                          state.applicationStatus != null)
                        ApplicationProgressCard(
                          applicationStatus: state.applicationStatus!,
                        )
                      else ...[
                        const Text(
                          'Unable to load application status.',
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: () {
                            homeCubit.getHomeData();
                          },

                          child: const Text('Try again'),
                        ),
                      ],

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Open Notifications
  Future<void> _openNotifications(BuildContext context) async {
    final notificationCubit = context.read<NotificationCubit>();
    final homeCubit = context.read<HomeCubit>();

    notificationCubit.getNotifications();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: notificationCubit,
          child: NotificationsScreen(student: student, homeCubit: homeCubit),
        ),
      ),
    );
  }

  // Confirm Sign Out
  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text(
            'Sign out?',

            style: TextStyle(
              color: Color(0xFF20365D),
              fontWeight: FontWeight.w600,
            ),
          ),

          content: const Text(
            'Are you sure you want to sign out of your account?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.primary),
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text(
                'Sign out',

                style: TextStyle(
                  color: Color(0xFFB45365),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await onSignOut();
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to sign out. Please try again.')),
      );
    }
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
            homeCubit: context.read<HomeCubit>(),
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
}
