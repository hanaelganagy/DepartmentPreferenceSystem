import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/core/theme/app_text_styles.dart';
import 'package:student_app/features/departments/presentation/cubit/department_cubit.dart';


class DepartmentSearchField extends StatelessWidget {
  const DepartmentSearchField({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      onChanged: (value) {
        context.read<DepartmentCubit>().searchDepartments(value);
      },
      style: AppTextStyles.body,
      decoration: InputDecoration(
        hintText: 'Search departments...',
        hintStyle: AppTextStyles.caption,

        prefixIcon: Icon(
          Icons.search,
          color: Colors.grey,
        ),

        filled: true,
        fillColor: AppColors.white,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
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
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
