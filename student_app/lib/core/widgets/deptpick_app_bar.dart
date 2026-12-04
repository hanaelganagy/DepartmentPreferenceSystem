import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';

class DeptPickAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onNotificationTap;
  final bool hasUnreadNotifications;

  const DeptPickAppBar({
    super.key,
    this.onNotificationTap,
    this.hasUnreadNotifications = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(80);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.white,
      automaticallyImplyLeading: false,
      toolbarHeight: 80,
      centerTitle: false,
      elevation: 0,
      surfaceTintColor: Colors.transparent,

      title: Image.asset(
        'assets/images/DeptPick Education Logo.png',
        height: 65,
      ),

      actions: [
        Container(
          margin: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFDCE2ED)),
          ),

          child: IconButton(
            onPressed: onNotificationTap,

            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.primary,
                  size: 25,
                ),

                if (hasUnreadNotifications)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.pink,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],

      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: Color(0xFFDCE2ED)),
      ),
    );
  }
}
