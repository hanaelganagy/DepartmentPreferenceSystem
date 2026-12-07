import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class AdminHeader extends StatelessWidget {
  final String pageTitle;
  final String adminName;
  final VoidCallback? onMenuTap;

  const AdminHeader({
    super.key,
    required this.pageTitle,
    required this.adminName,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (onMenuTap != null) ...[
            IconButton(
              onPressed: onMenuTap,
              icon: const Icon(Icons.menu, color: AppColors.primary),
            ),
            const SizedBox(width: 8),
          ],

          // Breadcrumbs
          Expanded(
            child: Text(
              'Admin Portal / $pageTitle',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Admin Profile
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  adminName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Administrator',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.lightBlue,
            child: Icon(Icons.person_outline, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
