import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'sidebar_item.dart';

class AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onLogout;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onLogout,
  });

  static const titles = [
    'Dashboard',
    'Registration Period',
    'Students',
    'Applications',
    'Allocation',
    'Results',
  ];

  static const icons = [
    Icons.dashboard_outlined,
    Icons.calendar_month_outlined,
    Icons.groups_outlined,
    Icons.assignment_outlined,
    Icons.account_tree_outlined,
    Icons.emoji_events_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Logo
            Padding(
              padding: const EdgeInsets.all(20),
              child: Image.asset(
                'assets/images/deptpick-hub-logo.png',
                height: 85,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Text(
                    'DeptPick Hub',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ),

            const Divider(height: 1),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    child: Text(
                      'WORKSPACE',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  for (int i = 0; i < titles.length; i++)
                    SidebarItem(
                      title: titles[i],
                      icon: icons[i],
                      isSelected: selectedIndex == i,
                      onTap: () => onItemSelected(i),
                    ),
                ],
              ),
            ),

            // Logout
            const Divider(height: 1),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onLogout,
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout_outlined,
                          color: AppColors.error,
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Sign out',
                          style: TextStyle(
                            color: AppColors.error,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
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
