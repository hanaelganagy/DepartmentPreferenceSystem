import 'package:flutter/material.dart';

import 'package:student_app/core/theme/app_colors.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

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
          'Help & FAQs',

          style: TextStyle(
            color: Color(0xFF20365D),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),

          children: [
            // Help Header
            const CircleAvatar(
              radius: 36,
              backgroundColor: Color(0xFFE9EEF9),

              child: Icon(
                Icons.menu_book_outlined,
                color: AppColors.primary,
                size: 34,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'How can we help?',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: Color(0xFF20365D),
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Find answers to common questions about DeptPick.',

              textAlign: TextAlign.center,

              style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
            ),

            const SizedBox(height: 28),

            _buildFaqItem(
              question: 'How do I register my preferences?',

              answer:
                  'Browse the available departments, rank your preferences, review your application and submit it.',
            ),

            _buildFaqItem(
              question: 'Can I save my preferences as a draft?',

              answer:
                  'Yes. You can save your preferences as a draft before confirming your application.',
            ),

            _buildFaqItem(
              question: 'Can I edit my submitted preferences?',

              answer:
                  'Editing depends on the allowed update period and registration rules.',
            ),

            _buildFaqItem(
              question: 'How is department allocation determined?',

              answer:
                  "Allocation follows the university's approved criteria, including academic results and department capacity.",
            ),

            _buildFaqItem(
              question: 'Can I change my academic information?',

              answer:
                  'No. Your academic information is retrieved from official university records.',
            ),

            _buildFaqItem(
              question: 'How will I receive important updates?',

              answer:
                  'Check the Notifications section for updates about registration, your application, and allocation.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqItem({required String question, required String answer}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      child: ExpansionTile(
        backgroundColor: Colors.white,
        collapsedBackgroundColor: Colors.white,

        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.primary,

        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),

        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),

          side: const BorderSide(color: Color(0xFFDCE2ED)),
        ),

        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),

          side: const BorderSide(color: Color(0xFFDCE2ED)),
        ),

        title: Text(
          question,

          style: const TextStyle(
            color: Color(0xFF20365D),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        children: [
          SizedBox(
            width: double.infinity,

            child: Text(
              answer,

              style: const TextStyle(
                color: Color(0xFF66758C),
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
