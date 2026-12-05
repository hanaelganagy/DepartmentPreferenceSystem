
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:student_app/features/departments/data/services/department_service.dart';
import 'package:student_app/features/departments/presentation/cubit/department_cubit.dart';
import 'package:student_app/features/departments/presentation/cubit/department_state.dart';
import 'package:student_app/features/departments/presentation/widgets/department_card.dart';
import 'package:student_app/features/departments/presentation/widgets/department_search_field.dart';
import 'package:student_app/features/preferences/presentation/screens/rank_preferences_screen.dart';

class AvailableDepartmentsScreen extends StatelessWidget {
  const AvailableDepartmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DepartmentCubit(
        departmentService: DepartmentService(),
      )..loadDepartments(),
      child: const _AvailableDepartmentsView(),
    );
  }
}

class _AvailableDepartmentsView extends StatelessWidget {
  const _AvailableDepartmentsView();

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
              border: Border.all(
                color: const Color(0xFFDCE2ED),
              ),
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
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 18,
                      ),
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

      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // Departments List
  Widget _buildDepartments(
    BuildContext context,
    DepartmentState state,
  ) {
    switch (state.status) {
      case DepartmentStatus.initial:
      case DepartmentStatus.loading:
        return const Padding(
          padding: EdgeInsets.all(35),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );

      case DepartmentStatus.failure:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 28,
              ),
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
            child: Center(
              child: Text('No departments found'),
            ),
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
  Widget _buildRankButton(
    BuildContext context,
    DepartmentState state,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed:
            state.status == DepartmentStatus.success &&
                state.departments.isNotEmpty
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<DepartmentCubit>(),
                      child: const RankDepartmentsScreen(),
                    ),
                  ),
                );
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
              style: AppTextStyles.button,
            ),
            SizedBox(width: 10),
            Icon(
              Icons.arrow_forward,
              size: 19,
            ),
          ],
        ),
      ),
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
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Home',
        ),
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
