import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/storage/session_service.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/application/presentation/screens/submission_success_screen.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/departments/data/models/department_model.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/preferences/presentation/cubit/preferences_cubit.dart';
import 'package:student_app/features/preferences/presentation/cubit/preferences_state.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';

class ReviewApplicationScreen extends StatefulWidget {
  final List<Department> departments;
  final StudentModel student;
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;

  const ReviewApplicationScreen({
    super.key,
    required this.departments,
    required this.student,
    required this.homeCubit,
    required this.notificationCubit,
  });

  @override
  State<ReviewApplicationScreen> createState() =>
      _ReviewApplicationScreenState();
}

class _ReviewApplicationScreenState extends State<ReviewApplicationScreen> {
  bool _isConfirmed = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferencesCubit, PreferencesState>(
  listener: (context, state) {
    if (state.status == PreferencesStatus.failure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage ?? 'Failed to submit application.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (state.status == PreferencesStatus.confirmed) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SubmissionSuccessScreen(
            student: widget.student,
            homeCubit: widget.homeCubit,
            notificationCubit: widget.notificationCubit,
          ),
        ),
      );
    }
  },
  child: Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),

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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                      'STEP 3 OF 3',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Text(
                    'Review Your Application',
                    style: TextStyle(
                      color: Color(0xFF20365D),
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Confirm your program and preference order before submitting.',
                    style: TextStyle(
                      color: Color(0xFF778398),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Student Information Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildStudentInfo(
                                'Student',
                                widget.student.fullName,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _buildStudentInfo(
                                'University ID',
                                widget.student.universityId,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        _buildStudentInfo(
                          'GPA',
                          widget.student.cumulativeGpa.toStringAsFixed(2),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Preference Order Title
                  const Text(
                    'Preference order',
                    style: TextStyle(
                      color: Color(0xFF20365D),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 7),

                  // Preferences Card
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
                      children: List.generate(widget.departments.length, (
                        index,
                      ) {
                        final department = widget.departments[index];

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
                                department.name,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (index != widget.departments.length - 1)
                              const Divider(
                                height: 1,
                                color: Color(0xFFE8E9EC),
                              ),
                          ],
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 17),

                  // Confirmation Checkbox
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 23,
                        height: 23,
                        child: Checkbox(
                          value: _isConfirmed,
                          onChanged: (value) {
                            setState(() {
                              _isConfirmed = value ?? false;
                            });
                          },
                          activeColor: AppColors.primary,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Text(
                            'I have reviewed my academic information and preference order.',
                            style: TextStyle(
                              color: Color(0xFF778398),
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Information Notice
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5FC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFC7E4F5)),
                    ),

                    child: const Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: Color(0xFF287A9F),
                          size: 22,
                        ),

                        SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            'You may edit your submission only during the university-configured update window.',
                            style: TextStyle(
                              color: Color(0xFF287A9F),
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: _isConfirmed
                          ? () {
                              context
                                  .read<PreferencesCubit>()
                                  .confirmPreferences();
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: BlocBuilder<PreferencesCubit, PreferencesState>(
                        builder: (context, state) {
                          if (state.status == PreferencesStatus.loading) {
                            return const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            );
                          }

                          return const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Confirm and submit',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(Icons.arrow_forward_rounded, size: 16),
                            ],
                          );
                        },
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
          ),
    );
  }

  Widget _buildStudentInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF778398), fontSize: 10),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF20365D),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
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

  Future<void> _openProfile(BuildContext context) async {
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
