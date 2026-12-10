import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import 'package:student_app/features/departments/data/models/department_model.dart';
import 'package:student_app/features/departments/data/services/department_service.dart';
import 'package:student_app/features/preferences/data/services/preferences_service.dart';

import 'department_state.dart';

class DepartmentCubit extends Cubit<DepartmentState> {
  final DepartmentService _departmentService;
  final PreferencesService _preferencesService;

  DepartmentCubit({
    required DepartmentService departmentService,
    PreferencesService? preferencesService,
  }) : _departmentService = departmentService,
       _preferencesService = preferencesService ?? PreferencesService(),
       super(const DepartmentState());

  Future<void> loadDepartments() async {
    emit(state.copyWith(
      status: DepartmentStatus.loading,
      clearError: true,
    ));

    try {
      final departments = await _departmentService.getDepartments();

      // Default order from API.
      var departmentOrderIds = departments
          .map((department) => department.id)
          .toList();

      // Try to restore the saved draft order.
      try {
        final draft = await _preferencesService.getDraft();

        if (draft is Map && draft['preferences'] is List) {
          final preferences = draft['preferences'] as List;

          final savedOrder = preferences
              .whereType<Map>()
              .toList()
            ..sort((a, b) {
              final priorityA = a['priority'] as int;
              final priorityB = b['priority'] as int;
              return priorityA.compareTo(priorityB);
            });

          final savedIds = savedOrder
              .map((item) => item['departmentId'])
              .whereType<int>()
              .toList();

          // Restore only if all loaded departments are represented.
          if (savedIds.length == departments.length &&
              savedIds.toSet().length == departments.length &&
              departments.every(
                (department) => savedIds.contains(department.id),
              )) {
            departmentOrderIds = savedIds;
          }
        }
      } catch (error) {
        // No saved draft or draft request failed.
        // Keep the default department order.
      }

      emit(state.copyWith(
        status: DepartmentStatus.success,
        departments: departments,
        filteredDepartments: departments,
        departmentOrderIds: departmentOrderIds,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: DepartmentStatus.failure,
        errorMessage: _getErrorMessage(error),
      ));
    }
  }

  String _getErrorMessage(Object error) {
    if (error is DioException) {
      final responseData = error.response?.data;

      if (responseData is Map) {
        final message = responseData['message'];

        if (message is String &&
            message.contains('Registration is not open')) {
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

  void searchDepartments(String query) {
    final filteredDepartments = _filterDepartments(
      state.departments,
      query,
    );

    emit(state.copyWith(
      searchQuery: query,
      filteredDepartments: List.unmodifiable(filteredDepartments),
    ));
  }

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

    emit(state.copyWith(
      departmentOrderIds: List.unmodifiable(updatedIds),
    ));
  }
}
