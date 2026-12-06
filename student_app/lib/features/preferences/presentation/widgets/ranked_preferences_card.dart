import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:student_app/features/departments/data/models/department_model.dart';

class RankedDepartmentCard extends StatelessWidget {
  final Department department;
  final int rank;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final int itemIndex;

  const RankedDepartmentCard({
    super.key,
    required this.department,
    required this.rank,
    required this.itemIndex,
    this.onMoveUp,
    this.onMoveDown,
  });

  Color get departmentColor {
    switch (department.code.toUpperCase()) {
      case 'CS':
        return AppColors.primary;
      case 'IT':
        return AppColors.secondary;
      case 'IS':
        return AppColors.pink;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E8EF)),
          ),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            minLeadingWidth: 0,
            horizontalTitleGap: 8,
            minVerticalPadding: 4,
            dense: true,

            // Rank number and department code
            leading: SizedBox(
              width: 82,
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$rank',
                      style: AppTextStyles.body.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: departmentColor,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      department.code,
                      style: AppTextStyles.button.copyWith(
                        fontSize: 13,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Department name and college
            title: Text(
              department.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              department.collegeName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                fontSize: 10,
                color: const Color(0xFF9CA3AF),
              ),
            ),

            // Move buttons and drag handle
            trailing: SizedBox(
              width: 62,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildMoveButton(
                        icon: Icons.keyboard_arrow_up,
                        onPressed: onMoveUp,
                      ),
                      const SizedBox(height: 3),
                      _buildMoveButton(
                        icon: Icons.keyboard_arrow_down,
                        onPressed: onMoveDown,
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  ReorderableDragStartListener(
                    index: itemIndex,
                    child: const SizedBox(
                      width: 22,
                      height: 44,
                      child: Center(
                        child: Icon(
                          Icons.drag_indicator,
                          color: Color(0xFFB8BEC9),
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMoveButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 26,
      height: 19,
      child: IconButton(
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 26, height: 19),
        icon: Icon(
          icon,
          size: 17,
          color: onPressed == null
              ? const Color(0xFFDCE1E9)
              : AppColors.primary,
        ),
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFFF2F4F8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
      ),
    );
  }
}
