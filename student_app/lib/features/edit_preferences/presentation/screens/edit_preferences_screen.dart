import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/storage/session_service.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/application/presentation/screens/submission_success_screen.dart';

import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/departments/data/models/department_model.dart';
import 'package:student_app/features/departments/data/services/department_service.dart';
import 'package:student_app/features/edit_preferences/presentation/cubit/edit_preferences_cubit.dart';
import 'package:student_app/features/edit_preferences/presentation/cubit/edit_preferences_state.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/preferences/data/services/preferences_service.dart';
import 'package:student_app/features/preferences/presentation/widgets/ranked_preferences_card.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';

class EditPreferencesScreen extends StatelessWidget {
  final StudentModel student;
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;
  final ApplicationCubit applicationCubit;

  const EditPreferencesScreen({
    super.key,
    required this.student,
    required this.homeCubit,
    required this.notificationCubit,
    required this.applicationCubit,
  });

  Future<void> _returnToSuccess(BuildContext context) async {
    await applicationCubit.loadApplication();

    if (!context.mounted) return;

    final updatedApplication = applicationCubit.state.application;

    if (updatedApplication == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load updated application.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider<ApplicationCubit>.value(
          value: applicationCubit,
          child: SubmissionSuccessScreen(
            student: student,
            homeCubit: homeCubit,
            notificationCubit: notificationCubit,
            applicationData: updatedApplication,
            wasUpdated: true,
          ),
        ),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditPreferencesCubit(
        departmentService: DepartmentService(),
        preferencesService: PreferencesService(),
      )..loadPreferences(),
      child: Builder(
        builder: (context) =>
            BlocListener<EditPreferencesCubit, EditPreferencesState>(
              listener: (context, state) {
                if (state.status == EditPreferencesStatus.failure) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.errorMessage ??
                            'Failed to update preferences. Please try again.',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }

                if (state.status == EditPreferencesStatus.updateSuccess) {
                  _returnToSuccess(context);
                }
              },
              child: Scaffold(
                backgroundColor: const Color(0xFFF5F6FA),

                // App Bar
                appBar: PreferredSize(
                  preferredSize: const Size.fromHeight(80),
                  child: BlocBuilder<NotificationCubit, NotificationState>(
                    bloc: notificationCubit,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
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
                            'EDIT YOUR APPLICATION',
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
                          'Edit your preferences',
                          style: TextStyle(
                            color: Color(0xFF20365D),
                            fontSize: 25,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'You can rearrange your department preferences '
                          'during the allowed editing period.',
                          style: TextStyle(
                            color: Color(0xFF778398),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 12),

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
                                Icons.info_outline,
                                color: Color(0xFF287A9F),
                                size: 22,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Arrange all departments according to '
                                  'your true order of priority. Your first '
                                  'choice will be priority 1.',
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

                        const SizedBox(height: 22),

                        _buildRankedDepartments(context),

                        const SizedBox(height: 18),

                        // Save Changes Button
                        BlocBuilder<EditPreferencesCubit, EditPreferencesState>(
                          builder: (context, state) {
                            final isUpdating =
                                state.status == EditPreferencesStatus.updating;

                            final isLoading =
                                state.status == EditPreferencesStatus.loading;

                            return SizedBox(
                              width: double.infinity,
                              height: 42,
                              child: ElevatedButton(
                                onPressed:
                                    isUpdating ||
                                        isLoading ||
                                        state.departments.isEmpty
                                    ? null
                                    : () {
                                        context
                                            .read<EditPreferencesCubit>()
                                            .updatePreferences();
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.white,
                                  disabledBackgroundColor: AppColors.primary
                                      .withValues(alpha: 0.5),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: isUpdating
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Save Changes',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            );
                          },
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
            ),
      ),
    );
  }

  Widget _buildRankedDepartments(BuildContext context) {
    return BlocBuilder<EditPreferencesCubit, EditPreferencesState>(
      builder: (context, state) {
        if (state.status == EditPreferencesStatus.loading ||
            state.status == EditPreferencesStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.departments.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 28),
                const SizedBox(height: 8),
                Text(
                  state.errorMessage ?? 'Failed to load preferences.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
                TextButton(
                  onPressed: () {
                    context.read<EditPreferencesCubit>().loadPreferences();
                  },
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final departmentsById = {
          for (final department in state.departments) department.id: department,
        };

        final List<Department> rankedDepartments = state.departmentOrderIds
            .where(departmentsById.containsKey)
            .map((id) => departmentsById[id]!)
            .toList();

        return ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: rankedDepartments.length,

          // Handle drag and drop.
          onReorderItem: (oldIndex, newIndex) {
            context.read<EditPreferencesCubit>().reorderDepartments(
              oldIndex,
              newIndex,
            );
          },

          itemBuilder: (context, index) {
            final department = rankedDepartments[index];

            return RankedDepartmentCard(
              key: ValueKey(department.id),
              department: department,
              rank: index + 1,
              itemIndex: index,

              // Move department up.
              onMoveUp: index == 0
                  ? null
                  : () {
                      context.read<EditPreferencesCubit>().reorderDepartments(
                        index,
                        index - 1,
                      );
                    },

              // Move department down.
              onMoveDown: index == rankedDepartments.length - 1
                  ? null
                  : () {
                      context.read<EditPreferencesCubit>().reorderDepartments(
                        index,
                        index + 1,
                      );
                    },
            );
          },
        );
      },
    );
  }

  // Open Notifications Screen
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
