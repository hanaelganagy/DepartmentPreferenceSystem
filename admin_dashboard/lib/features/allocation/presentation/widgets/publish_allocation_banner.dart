import 'package:admin_dashboard/features/allocation/presentation/widgets/allocation_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:admin_dashboard/core/theme/app_colors.dart';

class PublishResultsBar extends StatelessWidget {
  final bool isPublishing;
  final bool isPublished;
  final bool canPublish;
  final Future<void> Function() onPublish;

  const PublishResultsBar({
    super.key,
    required this.isPublishing,
    required this.isPublished,
    required this.canPublish,
    required this.onPublish,
  });

  Future<void> _handlePublish(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Approve & Publish Results?',
      message:
          'Once published, results will become visible to students. '
          'Student records will be updated and notifications will be sent.\n\n'
          'Please make sure you reviewed the preview before approving.',
      confirmLabel: 'Yes, Publish',
      confirmColor: AppColors.primary,
      icon: Icons.verified_outlined,
    );

    if (confirmed == true) {
      await onPublish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPublished
                      ? 'Results Published Successfully'
                      : 'Ready to Publish Results',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isPublished
                      ? 'Results are now visible to students. '
                            'Student records have been updated and notifications sent.'
                      : 'Review the allocation preview before publishing. '
                            'Publishing updates student records and sends notifications.',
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
            onPressed: isPublishing || isPublished || !canPublish
                ? null
                : () => _handlePublish(context),
            icon: isPublishing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    isPublished ? Icons.check_circle_outline : Icons.publish,
                  ),
            label: Text(
              isPublishing
                  ? 'Publishing...'
                  : isPublished
                  ? 'Published'
                  : 'Approve & Publish Results',
            ),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
