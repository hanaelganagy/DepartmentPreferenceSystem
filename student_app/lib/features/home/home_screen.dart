import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/networking/apiservice.dart';
import 'package:student_app/core/storage/session_service.dart';

import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/application/data/services/application_service.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/application/presentation/screens/registration_closed_screen.dart';
import 'package:student_app/features/application/presentation/screens/submitted_application_screen.dart';

import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/academic_profile/widgets/student_info_card.dart';
import 'package:student_app/features/departments/presentation/screens/departments_screen.dart';

import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/repository/notification_repository.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';

import 'package:student_app/features/splash/splash_screen.dart';

import 'cubit/home_cubit.dart';
import 'cubit/home_state.dart';
import 'repository/home_repository.dart';

import 'widgets/registration_card.dart';
import 'widgets/application_progress_card.dart';

class HomeScreen extends StatelessWidget {
  final StudentModel student;

  const HomeScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeCubit>(
          create: (_) => HomeCubit(HomeRepository(ApiService()))..getHomeData(),
        ),

        BlocProvider<NotificationCubit>(
          create: (_) =>
              NotificationCubit(NotificationRepository(ApiService()))
                ..getNotifications(),
        ),
      ],

      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: const Color(0xFFF5F6FA),

            // Shared App Bar
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(80),

              child: BlocBuilder<NotificationCubit, NotificationState>(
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
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  return RefreshIndicator(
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
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // Welcome Message
                          const Text(
                            'Welcome back!',

                            style: TextStyle(
                              color: Color(0xFF20365D),
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Manage your department preferences.',

                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),

                          const SizedBox(height: 24),

                          // Loading State
                          if (state is HomeLoading || state is HomeInitial)
                            const Padding(
                              padding: EdgeInsets.all(30),

                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),

                          // General Error State
                          if (state is HomeError)
                            _buildErrorCard(context, state.message),

                          // Registration Status
                          if (state is HomeSuccess) ...[
                            if (state.registrationStatus != null)
                              RegistrationCard(
                                registrationStatus: state.registrationStatus!,
                                onBrowseDepartments: () async {
                                  final registrationStatus =
                                      state.registrationStatus!;

                                  try {
                                    // Check whether the student already has a confirmed application.
                                    final application = await context
                                        .read<ApplicationCubit>()
                                        .checkConfirmedApplication();

                                    if (!context.mounted) return;

                                    // A confirmed application always opens its details first.
                                    if (application != null) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              SubmittedApplicationScreen(
                                                student: student,
                                                homeCubit: context
                                                    .read<HomeCubit>(),
                                                notificationCubit: context
                                                    .read<NotificationCubit>(),
                                              ),
                                        ),
                                      );
                                      return;
                                    }

                                    // No confirmed application and registration is closed.
                                    if (!registrationStatus.isOpen) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              RegistrationClosedScreen(
                                                notificationCubit: context
                                                    .read<NotificationCubit>(),
                                                closesAt: registrationStatus
                                                    .closesAt
                                                    ?.toIso8601String(),
                                              ),
                                        ),
                                      );
                                      return;
                                    }

                                    // Registration is open and the student has not submitted yet.
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AvailableDepartmentsScreen(
                                              student: student,
                                              homeCubit: context
                                                  .read<HomeCubit>(),
                                              notificationCubit: context
                                                  .read<NotificationCubit>(),
                                            ),
                                      ),
                                    );
                                  } catch (error) {
                                    if (!context.mounted) return;

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Could not check your application. Please try again.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              )
                            else
                              _buildErrorCard(
                                context,
                                state.registrationError ??
                                    'Unable to load registration status.',
                              ),
                          ],

                          const SizedBox(height: 24),

                          // Student Information
                          StudentInfoCard(student: student),

                          const SizedBox(height: 24),

                          // Application Progress
                          if (state is HomeSuccess) ...[
                            if (state.applicationStatus != null)
                              ApplicationProgressCard(
                                applicationStatus: state.applicationStatus!,
                              )
                            else
                              _buildErrorCard(
                                context,
                                state.applicationError ??
                                    'Unable to load application progress.',
                              ),
                          ],

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Shared Bottom Navigation Bar
            bottomNavigationBar: DeptPickBottomNavBar(
              currentIndex: 0,

              onTap: (index) {
                if (index == 2) {
                  _openNotifications(context);
                } else if (index == 3) {
                  _openProfile(context);
                }
              },
            ),
          );
        },
      ),
    );
  }

  // Open Notifications Screen
  Future<void> _openNotifications(BuildContext context) async {
    final notificationCubit = context.read<NotificationCubit>();

    notificationCubit.getNotifications();

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: notificationCubit,

          child: const NotificationsScreen(),
        ),
      ),
    );
  }

  // Open Profile Screen
  Future<void> _openProfile(BuildContext context) async {
    final homeCubit = context.read<HomeCubit>();

    final notificationCubit = context.read<NotificationCubit>();

    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (profileContext) {
          return MultiBlocProvider(
            providers: [
              BlocProvider<HomeCubit>.value(value: homeCubit),

              BlocProvider<NotificationCubit>.value(value: notificationCubit),
            ],

            child: ProfileScreen(
              student: student,

              onSignOut: () async {
                await _signOut(profileContext);
              },
            ),
          );
        },
      ),
    );
  }

  // Sign Out
  Future<void> _signOut(BuildContext context) async {
    await SessionService.logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,

      MaterialPageRoute(builder: (_) => SplashScreen()),

      (route) => false,
    );
  }

  // Error Card
  Widget _buildErrorCard(BuildContext context, String message) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(color: const Color(0xFFDCE2ED)),
      ),

      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 36),

          const SizedBox(height: 12),

          Text(
            message,
            textAlign: TextAlign.center,

            style: const TextStyle(color: Color(0xFF20365D), fontSize: 13),
          ),

          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: () {
              context.read<HomeCubit>().getHomeData();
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
}
