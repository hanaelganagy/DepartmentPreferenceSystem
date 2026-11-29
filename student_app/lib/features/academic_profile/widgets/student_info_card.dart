import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/features/auth/models/student_model.dart';

class StudentInfoCard extends StatelessWidget {
  final StudentModel student;

  const StudentInfoCard({super.key, required this.student});

  String getAcademicYear(int year) {
    switch (year) {
      case 1:
        return 'First year';
      case 2:
        return 'Second year';
      case 3:
        return 'Third year';
      case 4:
        return 'Fourth year';
      case 5:
        return 'Fifth year';
      default:
        return 'Year $year';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE2ED)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F4ED),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Color(0xFF238B68),
                  size: 24,
                ),
              ),

              const SizedBox(width: 10),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verified academic information',
                      style: TextStyle(
                        color: Color(0xFF20365D),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Retrieved from university records',
                      style: TextStyle(color: Color(0xFF778398), fontSize: 10),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F4ED),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Verified',
                  style: TextStyle(color: Color(0xFF238B68), fontSize: 10),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(color: Color(0xFFE5E9F0)),

          const SizedBox(height: 12),

          // Student Name & University ID
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: buildInfo('Student', student.fullName)),
              const SizedBox(width: 16),
              Expanded(child: buildInfo('University ID', student.universityId)),
            ],
          ),

          const SizedBox(height: 20),

          // College & Academic Year
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: buildInfo('College', student.collegeName)),
              const SizedBox(width: 16),
              Expanded(
                child: buildInfo(
                  'Academic year',
                  getAcademicYear(student.academicYear),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // GPA
          buildInfo(
            'Cumulative GPA',
            student.cumulativeGpa.toStringAsFixed(2),
            valueColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget buildInfo(
    String label,
    String value, {
    Color valueColor = const Color(0xFF20365D),
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF778398)),
        ),

        const SizedBox(height: 6),

        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
