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

// استيرادات شاشة النتيجة
import 'package:student_app/features/allocation_results/cubit/allocation_cubit.dart';
import 'package:student_app/features/allocation_results/repository/allocation_repository.dart';
import 'package:student_app/features/allocation_results/screens/allocation_result_screen.dart';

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
                          if (state is HomeLoading || state is HomeInitial)
                            const Padding(
                              padding: EdgeInsets.all(30),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          if (state is HomeError)
                            _buildErrorCard(context, state.message),
                          if (state is HomeSuccess) ...[
                            if (state.registrationStatus != null)
                              RegistrationCard(
                                registrationStatus: state.registrationStatus!,
                                onBrowseDepartments: () async {
                                  final registrationStatus =
                                      state.registrationStatus!;

                                  try {
                                    final applicationCubit = context
                                        .read<ApplicationCubit>();

                                    final application = await applicationCubit
                                        .checkConfirmedApplication();

                                    if (!context.mounted) return;

                                    if (application != null) {
                                      // Load application data into the Cubit before opening the screen.
                                      await applicationCubit.loadApplication();

                                      if (!context.mounted) return;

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
                                                applicationCubit:
                                                    applicationCubit,
                                              ),
                                        ),
                                      );
                                      return;
                                    }
                                    if (!registrationStatus.isOpen) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              RegistrationClosedScreen(
                                                notificationCubit: context
                                                    .read<NotificationCubit>(),
                                                student: student,
                                                homeCubit: context
                                                    .read<HomeCubit>(),
                                                closesAt: registrationStatus
                                                    .closesAt
                                                    ?.toIso8601String(),
                                              ),
                                        ),
                                      );
                                      return;
                                    }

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
                          StudentInfoCard(student: student),
                          const SizedBox(height: 24),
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
                          _buildAllocationResultCard(context),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            bottomNavigationBar: DeptPickBottomNavBar(
              currentIndex: 0,
              onTap: (index) {
                if (index == 1) {
                  _openApplication(context);
                } else if (index == 2) {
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

  // ✅ كارت عرض نتيجة التوزيع
  Widget _buildAllocationResultCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) =>
                  AllocationCubit(AllocationRepository(ApiService())),
              child: const AllocationResultScreen(),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE2ED)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.emoji_events_outlined,
                color: AppColors.primary,
                size: 25,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'View my allocation result',
                    style: TextStyle(
                      color: Color(0xFF20365D),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'See your allocated department and published reference.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.primary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNotifications(BuildContext context) async {
    final notificationCubit = context.read<NotificationCubit>();
    notificationCubit.getNotifications();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: notificationCubit,
          child: NotificationsScreen(
            student: student,
            homeCubit: context.read<HomeCubit>(),
          ),
        ),
      ),
    );
  }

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

  Future<void> _signOut(BuildContext context) async {
    await SessionService.logout();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => SplashScreen()),
      (route) => false,
    );
  }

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
