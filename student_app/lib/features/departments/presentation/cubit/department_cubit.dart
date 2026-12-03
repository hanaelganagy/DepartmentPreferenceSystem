import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/department_service.dart';
import 'department_state.dart';

class DepartmentCubit extends Cubit<DepartmentState> {
  final DepartmentService _departmentService;

  DepartmentCubit({
    required DepartmentService departmentService,
  })  : _departmentService = departmentService,
        super(const DepartmentState());

  // 1. Load departments from API
Future<void> loadDepartments() async {
  emit(
    state.copyWith(
      status: DepartmentStatus.loading,
      clearError: true,
    ),
  );

  try {
    final departments =
        await _departmentService.getDepartments();

    // Select all departments automatically
    final selectedIds = departments
        .map((department) => department.id)
        .toList();

    emit(
      state.copyWith(
        status: DepartmentStatus.success,
        departments: departments,
        filteredDepartments: departments,
        selectedDepartmentIds: selectedIds,
      ),
    );
  } catch (e) {
    emit(
      state.copyWith(
        status: DepartmentStatus.failure,
        errorMessage: e.toString(),
      ),
    );
  }
}


  // 2. Search departments
  void searchDepartments(String query) {
    final normalizedQuery = query.toLowerCase().trim();

    final filtered = state.departments.where((department) {
      return department.name
              .toLowerCase()
              .contains(normalizedQuery) ||
          department.code
              .toLowerCase()
              .contains(normalizedQuery) ||
          department.collegeName
              .toLowerCase()
              .contains(normalizedQuery);
    }).toList();

    emit(
      state.copyWith(
        searchQuery: query,
        filteredDepartments: filtered,
      ),
    );
  }
}
