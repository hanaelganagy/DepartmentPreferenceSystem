import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/features/departments/data/models/department_model.dart';
import '../../data/services/department_service.dart';
import 'department_state.dart';
import 'package:dio/dio.dart';

class DepartmentCubit extends Cubit<DepartmentState> {
  final DepartmentService _departmentService;

  DepartmentCubit({required DepartmentService departmentService})
    : _departmentService = departmentService,
      super(const DepartmentState());

  // 1. Load departments from API.
  Future<void> loadDepartments() async {
    emit(state.copyWith(status: DepartmentStatus.loading, clearError: true));

    try {
      final departments = await _departmentService.getDepartments();

      // Create the initial priority order from API department IDs.
      final departmentOrderIds = departments
          .map((department) => department.id)
          .toList();

      emit(
        state.copyWith(
          status: DepartmentStatus.success,
          departments: departments,
          filteredDepartments: departments,
          departmentOrderIds: departmentOrderIds,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: DepartmentStatus.failure,
          errorMessage: _getErrorMessage(error),
        ),
      );
    }
  }

  String _getErrorMessage(Object error) {
    if (error is DioException) {
      final responseData = error.response?.data;

      if (responseData is Map) {
        final message = responseData['message'];

        if (message is String && message.contains('Registration is not open')) {
          return 'Department selection is currently unavailable because the registration period is closed. Please check back when registration opens.';
        }
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Please check your internet connection and try again.';
      }
    }

    return 'We couldn’t load departments. Please try again later.';
  }

  // 2. Search departments.
  void searchDepartments(String query) {
    final filteredDepartments = _filterDepartments(state.departments, query);

    emit(
      state.copyWith(
        searchQuery: query,
        filteredDepartments: List.unmodifiable(filteredDepartments),
      ),
    );
  }

  // Filter departments by name, code, or college name.
  List<Department> _filterDepartments(
    List<Department> departments,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return List.of(departments);
    }

    return departments.where((department) {
      return department.name.toLowerCase().contains(normalizedQuery) ||
          department.code.toLowerCase().contains(normalizedQuery) ||
          department.collegeName.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  // 3. Reorder departments according to student priority.
  void reorderDepartments(int oldIndex, int newIndex) {
    if (state.status != DepartmentStatus.success) return;

    final updatedIds = List<int>.of(state.departmentOrderIds);

    if (oldIndex < 0 ||
        oldIndex >= updatedIds.length ||
        newIndex < 0 ||
        newIndex >= updatedIds.length) {
      return;
    }

    if (oldIndex == newIndex) return;

    final movedDepartmentId = updatedIds.removeAt(oldIndex);

    updatedIds.insert(newIndex, movedDepartmentId);

    emit(state.copyWith(departmentOrderIds: List.unmodifiable(updatedIds)));
  }
}
