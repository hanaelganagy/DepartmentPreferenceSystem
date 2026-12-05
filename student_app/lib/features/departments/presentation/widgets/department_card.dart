
import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:student_app/features/departments/data/models/department_model.dart';

class DepartmentCard extends StatelessWidget {
  final Department department;

  const DepartmentCard({
    super.key,
    required this.department,
  });

  // Department color based on its code.
  Color get departmentColor {
    switch (department.code.toUpperCase()) {
      case 'CS':
        return AppColors.primary;
      case 'IT':
        return AppColors.secondary;
      case 'IS':
        return AppColors.pink;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E8EF),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      child: ListTile(
        contentPadding: EdgeInsets.zero,
        minLeadingWidth: 0,
        horizontalTitleGap: 8,
        minVerticalPadding: 4,
        dense: true,

        // Department Code
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: departmentColor,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            department.code,
            style: AppTextStyles.button.copyWith(
              fontSize: 13,
            ),
          ),
        ),

        // Department Name
        title: Text(
          department.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),

        // College Name
        subtitle: Text(
          department.collegeName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            fontSize: 10,
            color: const Color(0xFF9CA3AF),
          ),
        ),

        // Enabled Indicator
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F7F1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check,
                size: 12,
                color: AppColors.green,
              ),
              SizedBox(width: 3),
              Text(
                'Enabled',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
