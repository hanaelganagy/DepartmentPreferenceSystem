import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';

class AllocationStatsCards extends StatelessWidget {
  final AllocationSummaryModel summary;
  final List<AllocationDepartmentModel> departments;

  const AllocationStatsCards({
    super.key,
    required this.summary,
    required this.departments,
  });

  Widget _buildStatCard(String title, String value, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // استخراج السعة لكل قسم ديناميكياً
    final cs = departments.firstWhere(
      (d) => d.code == 'CS',
      orElse: () => departments.first,
    );
    final it = departments.firstWhere(
      (d) => d.code == 'IT',
      orElse: () => departments.first,
    );
    final isDept = departments.firstWhere(
      (d) => d.code == 'IS',
      orElse: () => departments.first,
    );

    return Row(
      children: [
        _buildStatCard(
          'Total Students',
          summary.totalStudents.toString(),
          'Locked snapshot',
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          '${cs.code} Capacity',
          cs.capacity.toString(),
          'Locked snapshot',
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          '${it.code} Capacity',
          it.capacity.toString(),
          'Locked snapshot',
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          '${isDept.code} Capacity',
          isDept.capacity.toString(),
          'Locked snapshot',
        ),
      ],
    );
  }
}
