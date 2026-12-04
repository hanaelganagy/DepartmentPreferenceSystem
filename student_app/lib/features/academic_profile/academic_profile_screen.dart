import 'package:flutter/material.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/widgets/deptpick_app_bar.dart';

import 'package:student_app/features/auth/models/student_model.dart';
import 'package:student_app/features/home/home_screen.dart';

import 'widgets/student_info_card.dart';

class AcademicProfileScreen extends StatelessWidget {
  final StudentModel student;
  final VoidCallback? onContinue;

  const AcademicProfileScreen({
    super.key,
    required this.student,
    this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // Shared App Bar
      appBar: const DeptPickAppBar(),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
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
                        'ACADEMIC PROFILE',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Title
                    const Text(
                      'Confirm your academic profile',

                      style: TextStyle(
                        color: Color(0xFF20365D),
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Description
                    const Text(
                      'Please review your academic information before continuing.',

                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Student Information
                    StudentInfoCard(student: student),

                    const SizedBox(height: 20),

                    // Information Note
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EEF9),

                        borderRadius: BorderRadius.circular(12),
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
                              'Your academic information is retrieved from university records. If any information is incorrect, please contact student affairs.',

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

            // Continue Button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),

              child: SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton(
                  onPressed:
                      onContinue ??
                      () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HomeScreen(student: student),
                          ),
                          (route) => false,
                        );
                      },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Text(
                        'Information is correct',

                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),

                      SizedBox(width: 10),

                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
