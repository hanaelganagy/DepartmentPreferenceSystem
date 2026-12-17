import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/storage/session_service.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/departments/data/models/department_model.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/preferences/presentation/cubit/preferences_cubit.dart';
import 'package:student_app/features/preferences/presentation/screens/review_application_screen.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';

class DraftSavedScreen extends StatelessWidget {
  final List<Department> departments;
  final StudentModel student;
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;

  const DraftSavedScreen({
    super.key,
    required this.departments,
    required this.student,
    required this.homeCubit,
    required this.notificationCubit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Column(
            children: [
              const SizedBox(height: 4),

              // Draft Icon
              Container(
                width: 82,
                height: 82,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9EEF9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.primary,
                  size: 42,
                ),
              ),

              const SizedBox(height: 14),

              // Draft Saved Label
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EEF9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'DRAFT SAVED',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Title
              const Text(
                'Your preferences are saved',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF20365D),
                  fontSize: 25,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'You can return and finish your application '
                'before registration closes.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF778398),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              // Ranked Departments
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E8EF)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: List.generate(departments.length, (index) {
                    return Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,

                          minLeadingWidth: 0,
                          horizontalTitleGap: 8,
                          minVerticalPadding: 4,
                          dense: true,
                          leading: Container(
                            width: 23,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.cream,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          title: Text(
                            departments[index].name,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (index != departments.length - 1)
                          const Divider(height: 1, color: Color(0xFFE8E9EC)),
                      ],
                    );
                  }),
                ),
              ),

              const SizedBox(height: 14),

              // Warning Message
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
                child: const Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Color.fromARGB(255, 130, 101, 29),
                      size: 22,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'A draft is not an official application and will '
                        'not be included in allocation.',
                        style: TextStyle(
                          color: Color.fromARGB(255, 130, 101, 29),
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Continue Editing Button
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Continue editing',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Review and Submit Button
              SizedBox(
                width: double.infinity,
                height: 40,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider<PreferencesCubit>.value(
                          value: context.read<PreferencesCubit>(),
                          child: ReviewApplicationScreen(
                            departments: departments,
                            student: student,
                            homeCubit: homeCubit,
                            notificationCubit: notificationCubit,
                          ),
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: Color(0xFFD7DCE5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Review and submit',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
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
    );
  }

  Future<void> _openNotifications(BuildContext context) async {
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

  Future<void> _openProfile(BuildContext context) async {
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
