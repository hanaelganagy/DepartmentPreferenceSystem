import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';

class DeptPickBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const DeptPickBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: Color(0xFFDCE2ED))),
      ),

      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,

          child: Row(
            children: [
              buildNavItem(
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
              ),

              buildNavItem(
                index: 1,
                icon: Icons.description_outlined,
                activeIcon: Icons.description_rounded,
                label: 'Application',
              ),

              buildNavItem(
                index: 2,
                icon: Icons.notifications_none_rounded,
                activeIcon: Icons.notifications_rounded,
                label: 'Notifications',
              ),

              buildNavItem(
                index: 3,
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;

    final color = isSelected ? AppColors.primary : const Color(0xFF8995AA);

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),

        child: Column(
          children: [
            const Spacer(),

            Icon(isSelected ? activeIcon : icon, color: color, size: 24),

            const SizedBox(height: 5),

            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),

            const Spacer(),

            Container(
              height: 3,
              width: 22,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.pink : Colors.transparent,

                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
