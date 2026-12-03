import 'package:student_app/features/departments/data/models/department_model.dart';

enum DepartmentStatus {
  initial,
  loading,
  success,
  failure,
}

class DepartmentState {
  final DepartmentStatus status;
  final List<Department> departments;
  final List<Department> filteredDepartments;
  final List<int> selectedDepartmentIds;
  final String searchQuery;
  final String? errorMessage;

  const DepartmentState({
    this.status = DepartmentStatus.initial,
    this.departments = const [],
    this.filteredDepartments = const [],
    this.selectedDepartmentIds = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  DepartmentState copyWith({
    DepartmentStatus? status,
    List<Department>? departments,
    List<Department>? filteredDepartments,
    List<int>? selectedDepartmentIds,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DepartmentState(
      status: status ?? this.status,
      departments: departments ?? this.departments,
      filteredDepartments:
          filteredDepartments ?? this.filteredDepartments,
      selectedDepartmentIds:
          selectedDepartmentIds ?? this.selectedDepartmentIds,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage:
          clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
