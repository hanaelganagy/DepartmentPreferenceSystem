import 'package:flutter/material.dart';
import 'package:student_app/core/storage/session_service.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';
import 'package:student_app/core/widgets/deptpick_bottom_nav_bar.dart';
import 'package:student_app/features/application/presentation/cubit/application_cubit.dart';
import 'package:student_app/features/application/presentation/screens/submitted_application_screen.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/departments/presentation/cubit/department_cubit.dart';
import 'package:student_app/features/departments/presentation/cubit/department_state.dart';
import 'package:student_app/features/home/cubit/home_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_cubit.dart';
import 'package:student_app/features/notifications/cubit/notification_state.dart';
import 'package:student_app/features/notifications/notifications_screen.dart';
import 'package:student_app/features/preferences/presentation/screens/draft_saved_screen.dart';
import 'package:student_app/features/preferences/presentation/screens/review_application_screen.dart';
import 'package:student_app/features/preferences/presentation/widgets/ranked_preferences_card.dart';
import 'package:student_app/features/preferences/data/services/preferences_service.dart';
import 'package:student_app/features/preferences/presentation/cubit/preferences_cubit.dart';
import 'package:student_app/features/preferences/presentation/cubit/preferences_state.dart';
import 'package:student_app/features/profile/pages/profile_screen.dart';
import 'package:student_app/features/splash/splash_screen.dart';

class RankDepartmentsScreen extends StatelessWidget {
  final StudentModel student;
  final HomeCubit homeCubit;
  final NotificationCubit notificationCubit;

  const RankDepartmentsScreen({
    super.key,
    required this.student,
    required this.homeCubit,
    required this.notificationCubit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PreferencesCubit(preferencesService: PreferencesService()),
      child: Builder(
        builder: (context) => BlocListener<PreferencesCubit, PreferencesState>(
          listener: (context, state) {
            if (state.status == PreferencesStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.errorMessage ??
                        'Failed to save draft. Please try again.',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }

            if (state.status == PreferencesStatus.draftSaved) {
              final preferencesCubit = context.read<PreferencesCubit>();
              final departmentState = context.read<DepartmentCubit>().state;

              final departmentsById = {
                for (final department in departmentState.departments)
                  department.id: department,
              };

              final orderedDepartments = departmentState.departmentOrderIds
                  .where(departmentsById.containsKey)
                  .map((id) => departmentsById[id]!)
                  .toList();

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MultiBlocProvider(
                    providers: [
                      BlocProvider<PreferencesCubit>.value(
                        value: preferencesCubit,
                      ),
                      BlocProvider<HomeCubit>.value(value: homeCubit),
                      BlocProvider<NotificationCubit>.value(
                        value: notificationCubit,
                      ),
                    ],
                    child: DraftSavedScreen(
                      departments: orderedDepartments,
                      student: student,
                      homeCubit: homeCubit,
                      notificationCubit: notificationCubit,
                    ),
                  ),
                ),
              );
            }
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF5F6FA),

            // App Bar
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
                        'STEP 2 OF 3',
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
                      'Rank your preferences',
                      style: TextStyle(
                        color: Color(0xFF20365D),
                        fontSize: 25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Use the controls to arrange departments in your true order of priority.',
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
                            Icons.warning_amber_rounded,
                            color: Color(0xFF287A9F),
                            size: 22,
                          ),

                          SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              'Allocation considers your order, GPA, eligibility, and available seats. Popularity '
                              'does not increase allocation priority. ',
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

                    // Action Buttons
                    Builder(
                      builder: (buttonContext) {
                        return Row(
                          children: [
                            // Save Draft Button
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                height: 40,
                                child: ElevatedButton(
                                  onPressed: () {
                                    final departmentIds = buttonContext
                                        .read<DepartmentCubit>()
                                        .state
                                        .departmentOrderIds;

                                    buttonContext
                                        .read<PreferencesCubit>()
                                        .saveDraft(departmentIds);
                                  },

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.white,
                                    foregroundColor: AppColors.primary,
                                    elevation: 0,
                                    side: const BorderSide(
                                      color: Color(0xFFDCE2ED),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),

                                  child: const Text(
                                    'Save draft',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Review Preferences Button
                            Expanded(
                              flex: 3,
                              child: SizedBox(
                                height: 40,
                                child: ElevatedButton(
                                  onPressed: () {
                                    final departmentState = context
                                        .read<DepartmentCubit>()
                                        .state;

                                    final departmentsById = {
                                      for (final department
                                          in departmentState.departments)
                                        department.id: department,
                                    };

                                    final orderedDepartments = departmentState
                                        .departmentOrderIds
                                        .where(departmentsById.containsKey)
                                        .map((id) => departmentsById[id]!)
                                        .toList();

                                    if (orderedDepartments.length != 3) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please make sure all departments are loaded.',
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
                                            BlocProvider<
                                              PreferencesCubit
                                            >.value(
                                              value: context
                                                  .read<PreferencesCubit>(),
                                            ),
                                            BlocProvider<HomeCubit>.value(
                                              value: homeCubit,
                                            ),
                                            BlocProvider<
                                              NotificationCubit
                                            >.value(value: notificationCubit),
                                          ],
                                          child: ReviewApplicationScreen(
                                            departments: orderedDepartments,
                                            student: student,
                                            homeCubit: homeCubit,
                                            notificationCubit:
                                                notificationCubit,
                                          ),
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

                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Review preferences',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 6),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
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
    return BlocBuilder<DepartmentCubit, DepartmentState>(
      builder: (context, state) {
        if (state.status == DepartmentStatus.loading ||
            state.status == DepartmentStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }

        // Create a map to find departments by their IDs.
        final departmentsById = {
          for (final department in state.departments) department.id: department,
        };

        // Display departments in their saved ranking order.
        final rankedDepartments = state.departmentOrderIds
            .where(departmentsById.containsKey)
            .map((id) => departmentsById[id]!)
            .toList();

        if (state.status == DepartmentStatus.failure) {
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
        }

        return ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: rankedDepartments.length,

          // Handle drag and drop.
          onReorderItem: (oldIndex, newIndex) {
            context.read<DepartmentCubit>().reorderDepartments(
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
                      context.read<DepartmentCubit>().reorderDepartments(
                        index,
                        index - 1,
                      );
                    },

              // Move department down.
              onMoveDown: index == rankedDepartments.length - 1
                  ? null
                  : () {
                      context.read<DepartmentCubit>().reorderDepartments(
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
