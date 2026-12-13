import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';

class AllocationSummaryPanel extends StatelessWidget {
  final AllocationSummaryModel summary;
  final List<AllocationDepartmentModel> departments; // ضفنا دي

  const AllocationSummaryPanel({
    super.key,
    required this.summary,
    required this.departments,
  });

  int _getCapacity(String code) {
    final dept = departments.firstWhere(
      (d) => d.code == code,
      orElse: () => departments.first,
    );
    return dept.capacity;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Allocation summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Run allocation to confirm acceptance totals.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),

              _buildStatBox(
                title: 'Total Accepted',
                value: summary.totalAccepted.toString(),
                color: AppColors.success,
                bgColor: AppColors.lightGreen,
              ),
              const SizedBox(height: 12),
              _buildStatBox(
                title: 'Total Unallocated',
                value: summary.totalUnallocated.toString(),
                color: AppColors.error,
                bgColor: AppColors.lightRed,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              _buildSeatRow(
                'CS seats filled',
                summary.csSeatsFilled,
                _getCapacity('CS'),
              ),
              const SizedBox(height: 12),
              _buildSeatRow(
                'IT seats filled',
                summary.itSeatsFilled,
                _getCapacity('IT'),
              ),
              const SizedBox(height: 12),
              _buildSeatRow(
                'IS seats filled',
                summary.isSeatsFilled,
                _getCapacity('IS'),
              ),

              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),

              Text(
                '${summary.totalStudents} eligible applicants · '
                '${summary.totalStudents - summary.totalAccepted - summary.totalUnallocated} draft/not-started applications excluded.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.lightYellow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.warning.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Review before approval',
                style: TextStyle(
                  color: AppColors.warning,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Movement does not guarantee acceptance. Every incoming candidate is re-ranked by GPA.\n\nCS and IT overflow badges record the next preference at that stage, not the final placement.',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatBox({
    required String title,
    required String value,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeatRow(String label, int filled, int capacity) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        Text(
          '$filled / $capacity',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
