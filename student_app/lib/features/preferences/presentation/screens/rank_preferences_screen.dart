import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/features/departments/presentation/cubit/department_cubit.dart';
import 'package:student_app/features/departments/presentation/cubit/department_state.dart';
import 'package:student_app/features/preferences/presentation/widgets/ranked_preferences_card.dart';

class RankDepartmentsScreen extends StatelessWidget {
  const RankDepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // App Bar
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        toolbarHeight: 80,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,

        title: Image.asset(
          'assets/images/DeptPick Education Logo.png',
          height: 65,
        ),

        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDCE2ED)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const IconButton(
              onPressed: null,
              icon: Icon(
                Icons.notifications_none_rounded,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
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
                  fontSize: 26,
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
              // Action Buttons
              Row(
                children: [
                  // Save Draft Button
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () {},

                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          side: const BorderSide(color: Color(0xFFDCE2ED)),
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
                        onPressed: () {},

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
                            Icon(Icons.arrow_forward_rounded, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildRankedDepartments(BuildContext context) {
    return BlocBuilder<DepartmentCubit, DepartmentState>(
      builder: (context, state) {
        if (state.status == DepartmentStatus.loading ||
            state.status == DepartmentStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == DepartmentStatus.failure) {
          return const Center(child: Text('Failed to load departments'));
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

  // Bottom Navigation
  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: 1,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.white,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: const Color(0xFF9CA3AF),
      elevation: 0,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(
          icon: Icon(Icons.description_outlined),
          label: 'Application',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.notifications_none),
          label: 'Notifications',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }
}
