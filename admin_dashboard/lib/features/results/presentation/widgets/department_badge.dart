import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_colors.dart';

class DepartmentBadge extends StatelessWidget {
  final String departmentCode;

  const DepartmentBadge({super.key, required this.departmentCode});

  @override
  Widget build(BuildContext context) {
    late Color backgroundColor;
    late Color textColor;
    late String label;

    switch (departmentCode.toUpperCase()) {
      case 'CS':
        backgroundColor = AppColors.lightBlue;
        textColor = AppColors.primary;
        label = 'CS';
        break;

      case 'IT':
        backgroundColor = AppColors.lightGreen;
        textColor = AppColors.success;
        label = 'IT';
        break;

      case 'IS':
        backgroundColor = AppColors.lightYellow;
        textColor = AppColors.warning;
        label = 'IS';
        break;

      default:
        backgroundColor = AppColors.lightRed;
        textColor = AppColors.error;
        label = 'Unallocated';
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
