import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/storage/session_service.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/application/presentation/screens/submitted_application_screen.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/departments/data/services/department_service.dart';
import 'package:student_app/features/departments/presentation/cubit/department_cubit.dart';
import 'package:student_app/features/departments/presentation/cubit/department_state.dart';
import 'package:student_app/features/departments/presentation/widgets/department_card.dart';
import 'package:student_app/features/departments/presentation/widgets/department_search_field.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/preferences/presentation/screens/rank_preferences_screen.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';

class AvailableDepartmentsScreen extends StatelessWidget {
  final StudentModel student;
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;

  const AvailableDepartmentsScreen({
    super.key,
    required this.student,
    required this.homeCubit,
    required this.notificationCubit,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: homeCubit),
        BlocProvider.value(value: notificationCubit),
        BlocProvider(
          create: (_) =>
              DepartmentCubit(departmentService: DepartmentService())
                ..loadDepartments(),
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),

        // App Bar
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
        // Screen Body
        body: SafeArea(
          child: BlocBuilder<DepartmentCubit, DepartmentState>(
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (Navigator.canPop(context)) ...[
                      TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Back'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Section Label
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EEF9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'GENERAL COMPUTERS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Screen Title
                    Text(
                      'Available departments',
                      style: AppTextStyles.heading.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF20365D),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Screen Description
                    Text(
                      'All departments are included. Arrange them '
                      'in your preferred order of priority.',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 13,
                        height: 1.5,
                        color: const Color(0xFF778398),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Search Field
                    const DepartmentSearchField(),

                    const SizedBox(height: 12),

                    // Departments List
                    _buildDepartments(context, state),

                    const SizedBox(height: 10),

                    // Navigate to Ranking Screen
                    _buildRankButton(context, state),
                  ],
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: DeptPickBottomNavBar(
          currentIndex: 1,
          onTap: (index) {
            if (index == 0) {
              Navigator.popUntil(context, (route) => route.isFirst);
            } else if (index == 2) {
              _openNotifications(context);
            } else if (index == 3) {
              _openProfile(context);
            }
          },
        ),
      ),
    );
  }

  // Departments List
  Widget _buildDepartments(BuildContext context, DepartmentState state) {
    switch (state.status) {
      case DepartmentStatus.initial:
      case DepartmentStatus.loading:
        return const Padding(
          padding: EdgeInsets.all(35),
          child: Center(child: CircularProgressIndicator()),
        );

      case DepartmentStatus.failure:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 28),
              const SizedBox(height: 8),
              Text(
                state.errorMessage ?? 'Failed to load departments',
                textAlign: TextAlign.center,
                style: AppTextStyles.body,
              ),
              TextButton(
                onPressed: () {
                  context.read<DepartmentCubit>().loadDepartments();
                },
                child: const Text('Try again'),
              ),
            ],
          ),
        );

      case DepartmentStatus.success:
        if (state.filteredDepartments.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('No departments found')),
          );
        }

        return Column(
          children: state.filteredDepartments.map((department) {
            return DepartmentCard(
              key: ValueKey(department.id),
              department: department,
            );
          }).toList(),
        );
    }
  }

  // Rank Button

  Widget _buildRankButton(BuildContext context, DepartmentState state) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed:
            state.status == DepartmentStatus.success &&
                state.departments.isNotEmpty
            ? () async {
                try {
                  final applicationCubit = context.read<ApplicationCubit>();

                  final application = await applicationCubit
                      .checkConfirmedApplication();

                  if (!context.mounted) return;

                  if (application != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubmittedApplicationScreen(
                          student: student,
                          homeCubit: homeCubit,
                          notificationCubit: notificationCubit,
                          applicationCubit: applicationCubit,
                        ),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MultiBlocProvider(
                        providers: [
                          BlocProvider<DepartmentCubit>.value(
                            value: context.read<DepartmentCubit>(),
                          ),
                          BlocProvider<NotificationCubit>.value(
                            value: notificationCubit,
                          ),
                        ],
                        child: RankDepartmentsScreen(
                          student: student,
                          homeCubit: homeCubit,
                          notificationCubit: notificationCubit,
                        ),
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
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: const Color(0xFFAFB5C2),
          disabledForegroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Rank all departments',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            SizedBox(width: 10),
            Icon(Icons.arrow_forward, size: 19),
          ],
        ),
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

          child: NotificationsScreen(student: student, homeCubit: homeCubit),
        ),
      ),
    );
  }

  // Open Profile Screen
  Future<void> _openProfile(BuildContext context) async {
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
}
