import 'package:flutter/material.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/features/auth/models/student_model.dart';

class ProfileHeader extends StatelessWidget {
  final StudentModel student;

  const ProfileHeader({super.key, required this.student});

  // Get the first two initials from the student's name
  String _getInitials(String name) {
    final names = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (names.isEmpty) return '?';

    return names.take(2).map((part) => part[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Student Avatar
        CircleAvatar(
          radius: 42,
          backgroundColor: AppColors.cream,

          child: Text(
            _getInitials(student.fullName),

            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Student Name
        Text(
          student.fullName,

          textAlign: TextAlign.center,

          style: const TextStyle(
            color: Color(0xFF20365D),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 6),

        // University ID
        Text(
          student.universityId,

          style: const TextStyle(color: Color(0xFF8995AA), fontSize: 13),
        ),

        const SizedBox(height: 4),

        // College Name
        Text(
          student.collegeName,

          textAlign: TextAlign.center,

          style: const TextStyle(color: Color(0xFF66758C), fontSize: 13),
        ),

        const SizedBox(height: 12),

        // Verified Student
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

          decoration: BoxDecoration(
            color: const Color(0xFFE0F4EB),
            borderRadius: BorderRadius.circular(20),
          ),

          child: const Row(
            mainAxisSize: MainAxisSize.min,

            children: [
              Icon(Icons.verified_outlined, color: Color(0xFF26966C), size: 15),

              SizedBox(width: 5),

              Text(
                'Verified student',

                style: TextStyle(
                  color: Color(0xFF26966C),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
