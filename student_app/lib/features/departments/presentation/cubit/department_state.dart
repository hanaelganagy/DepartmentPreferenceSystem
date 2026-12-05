import 'package:student_app/features/departments/data/models/department_model.dart';

enum DepartmentStatus {
  initial,
  loading,
  success,
  failure,
}

class DepartmentState {
  final DepartmentStatus status;

  // All departments returned from the API.
  final List<Department> departments;

  // Departments displayed after applying the search.
  final List<Department> filteredDepartments;

  // IDs of all three departments in the student's priority order.
  final List<int> departmentOrderIds;

  final String searchQuery;
  final String? errorMessage;

  const DepartmentState({
    this.status = DepartmentStatus.initial,
    this.departments = const [],
    this.filteredDepartments = const [],
    this.departmentOrderIds = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  DepartmentState copyWith({
    DepartmentStatus? status,
    List<Department>? departments,
    List<Department>? filteredDepartments,
    List<int>? departmentOrderIds,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DepartmentState(
      status: status ?? this.status,
      departments: departments ?? this.departments,
      filteredDepartments:
          filteredDepartments ?? this.filteredDepartments,
      departmentOrderIds:
          departmentOrderIds ?? this.departmentOrderIds,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage:
          clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}