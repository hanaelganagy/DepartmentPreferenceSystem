
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:student_app/features/departments/presentation/cubit/department_cubit.dart';

class DepartmentSearchField extends StatelessWidget {
  const DepartmentSearchField({super.key});

  @override
  Widget build(BuildContext context) {
    return TextField(
      textInputAction: TextInputAction.search,

      // Search departments through Cubit.
      onChanged: (value) {
        context.read<DepartmentCubit>().searchDepartments(value);
      },

      style: AppTextStyles.body.copyWith(
        fontSize: 13,
      ),

      decoration: InputDecoration(
        hintText: 'Search departments...',
        hintStyle: AppTextStyles.caption.copyWith(
          fontSize: 12,
          color: const Color(0xFF9CA3AF),
        ),

        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: Color(0xFF9CA3AF),
        ),

        filled: true,
        fillColor: AppColors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFE5E8EF),
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0xFFE5E8EF),
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
