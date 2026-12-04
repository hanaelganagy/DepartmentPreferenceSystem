import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';

import '../models/application_status.dart';

class ApplicationProgressCard extends StatelessWidget {
  final ApplicationStatus applicationStatus;

  const ApplicationProgressCard({super.key, required this.applicationStatus});

  @override
  Widget build(BuildContext context) {
    final bool hasDraft = applicationStatus == ApplicationStatus.draftSaved;

    final bool isSubmitted = applicationStatus == ApplicationStatus.submitted;

    final int completedSteps = isSubmitted
        ? 3
        : hasDraft
        ? 2
        : 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCE2ED)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // Card Title
          const Text(
            'Application Progress',
            style: TextStyle(
              color: Color(0xFF20365D),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Track your registration progress.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),

          const SizedBox(height: 18),

          // Progress Bar
          LinearProgressIndicator(
            value: completedSteps / 3,
            minHeight: 6,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: const Color(0xFFE9EEF9),
            color: AppColors.primary,
          ),

          const SizedBox(height: 8),

          Text(
            '$completedSteps of 3 steps completed',
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),

          const SizedBox(height: 22),

          // Step 1
          _buildStep(
            number: 1,
            title: 'Verify academic information',
            subtitle: 'Completed',
            isCompleted: true,
          ),

          _buildConnector(),

          // Step 2
          _buildStep(
            number: 2,
            title: 'Rank your preferences',
            subtitle: isSubmitted
                ? 'Completed'
                : hasDraft
                ? 'Draft saved'
                : 'Next step',
            isCompleted: hasDraft || isSubmitted,
            isActive: !hasDraft && !isSubmitted,
          ),

          _buildConnector(),

          // Step 3
          _buildStep(
            number: 3,
            title: 'Review & submit',
            subtitle: isSubmitted
                ? 'Completed'
                : hasDraft
                ? 'Next step'
                : 'Pending',
            isCompleted: isSubmitted,
            isActive: hasDraft,
          ),
        ],
      ),
    );
  }

  Widget _buildStep({
    required int number,
    required String title,
    required String subtitle,
    bool isCompleted = false,
    bool isActive = false,
  }) {
    final Color iconColor = isCompleted
        ? const Color(0xFF26966C)
        : isActive
        ? AppColors.primary
        : const Color(0xFF8995AA);

    final Color backgroundColor = isCompleted
        ? const Color(0xFFE0F4EB)
        : isActive
        ? const Color(0xFFE9EEF9)
        : const Color(0xFFF0F2F6);

    return Row(
      children: [
        // Step Circle
        Container(
          width: 38,
          height: 38,

          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),

          child: Center(
            child: isCompleted
                ? Icon(Icons.check_rounded, color: iconColor, size: 23)
                : Text(
                    '$number',
                    style: TextStyle(
                      color: iconColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),

        const SizedBox(width: 12),

        // Step Information
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF20365D),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 4),

              Text(subtitle, style: TextStyle(color: iconColor, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnector() {
    return Padding(
      padding: const EdgeInsets.only(left: 18),

      child: Container(width: 2, height: 20, color: const Color(0xFFDCE2ED)),
    );
  }
}
