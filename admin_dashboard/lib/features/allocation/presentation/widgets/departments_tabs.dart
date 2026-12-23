import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';

class DepartmentsTabBar extends StatelessWidget {
  final List<AllocationDepartmentModel> departments;
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const DepartmentsTabBar({
    super.key,
    required this.departments,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: List.generate(departments.length, (index) {
          final dept = departments[index];
          final isSelected = index == selectedIndex;

          return Expanded(
            child: GestureDetector(
              onTap: () => onTabChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dept.code,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.white.withOpacity(0.2)
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${dept.students.length}',
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dept.departmentName,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.white.withOpacity(0.9)
                            : AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
