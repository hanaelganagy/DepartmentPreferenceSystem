import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_colors.dart';

class AllocationRunBanner extends StatelessWidget {
  final Future<void> Function() onRun;
  final bool isLoading;
  final bool hasRun;

  const AllocationRunBanner({
    super.key,
    required this.onRun,
    required this.isLoading,
    required this.hasRun,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasRun ? 'Allocation Completed' : 'Ready to Run Allocation',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  hasRun
                      ? 'The allocation round has been created successfully.'
                      : 'Process eligible applicants and allocate students to departments.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          ElevatedButton.icon(
            onPressed: isLoading || hasRun
                ? null
                : () async {
                    await onRun();
                  },
            icon: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(hasRun ? Icons.check_circle_outline : Icons.play_arrow),
            label: Text(
              isLoading
                  ? 'Running...'
                  : hasRun
                  ? 'Allocation Completed'
                  : 'Run Allocation',
            ),
          ),
        ],
      ),
    );
  }
}
