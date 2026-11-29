import 'package:flutter/material.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/features/auth/models/student_model.dart';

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
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button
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

              // Verified Record Badge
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
                  'VERIFIED RECORD',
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
                'Academic profile',
                style: TextStyle(
                  color: Color(0xFF20365D),
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              // Description
              const Text(
                'Please review your official information '
                'before continuing.',
                style: TextStyle(
                  color: Color(0xFF778398),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 22),

              // Student Information
              StudentInfoCard(student: student),

              const SizedBox(height: 12),

              // Information Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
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
                        'This information is verified '
                        'and cannot be edited in DeptPick.',
                        style: TextStyle(
                          color: Color(0xFF287A9F),
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Continue Button
              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton(
                  onPressed: onContinue,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: const Color(0xFFAFB5C2),
                    disabledForegroundColor: AppColors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Information is correct',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      SizedBox(width: 12),

                      Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
