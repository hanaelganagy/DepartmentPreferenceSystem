import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class ApplicationStatusBadge extends StatelessWidget {
  final String status;

  const ApplicationStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late Color backgroundColor;
    late Color textColor;

    switch (status) {
      case 'Confirmed':
        backgroundColor = const Color(0xFFE9F8F1);
        textColor = const Color(0xFF167653);
        break;

      case 'Draft':
        backgroundColor = const Color(0xFFFFF8E8);
        textColor = const Color(0xFF94651C);
        break;

      case 'Not Started':
        backgroundColor = const Color(0xFFF0F3F6);
        textColor = const Color(0xFF526174);
        break;

      default:
        backgroundColor = AppColors.lightBlue;
        textColor = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
