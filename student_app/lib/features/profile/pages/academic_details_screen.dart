import 'package:flutter/material.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/academic_profile/widgets/student_info_card.dart';

class AcademicDetailsScreen extends StatelessWidget {
  final StudentModel student;

  const AcademicDetailsScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        title: const Text(
          'Academic profile',
          style: TextStyle(
            color: Color(0xFF20365D),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // Verified Badge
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
                  'VERIFIED RECORD',

                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Academic information',

                style: TextStyle(
                  color: Color(0xFF20365D),
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'View your official university information.',

                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 24),

              // Reusable Student Information Card
              StudentInfoCard(student: student),

              const SizedBox(height: 16),

              // Information Note
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: const Color(0xFFE9F4FC),
                  borderRadius: BorderRadius.circular(12),

                  border: Border.all(color: const Color(0xFFCDE5F4)),
                ),

                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 22,
                    ),

                    SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'This information is verified and cannot be edited in DeptPick.',

                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
