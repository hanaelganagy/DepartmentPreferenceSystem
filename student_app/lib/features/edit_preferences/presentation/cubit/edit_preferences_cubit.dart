
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_app/features/departments/data/models/department_model.dart';
import 'package:student_app/features/departments/data/services/department_service.dart';
import 'package:student_app/features/preferences/data/services/preferences_service.dart';

import 'edit_preferences_state.dart';

class EditPreferencesCubit extends Cubit<EditPreferencesState> {
  final DepartmentService _departmentService;
  final PreferencesService _preferencesService;

  EditPreferencesCubit({
    required DepartmentService departmentService,
    required PreferencesService preferencesService,
  })  : _departmentService = departmentService,
        _preferencesService = preferencesService,
        super(const EditPreferencesState());

  // Load departments and the student's confirmed preference order.
  Future<void> loadPreferences() async {
    emit(
      state.copyWith(
        status: EditPreferencesStatus.loading,
        clearError: true,
      ),
    );

    try {
      final results = await Future.wait([
        _departmentService.getDepartments(),
        _preferencesService.getMyPreferences(),
      ]);

      final departments = results[0] as List<Department>;
      final response = results[1];

      if (response is! Map || response['preferences'] is! List) {
        throw Exception('Invalid confirmed preferences response.');
      }

      final preferences = (response['preferences'] as List)
          .whereType<Map>()
          .toList();

      preferences.sort((a, b) {
        final priorityA = int.tryParse(
              a['priority']?.toString() ?? '',
            ) ??
            0;

        final priorityB = int.tryParse(
              b['priority']?.toString() ?? '',
            ) ??
            0;

        return priorityA.compareTo(priorityB);
      });

      final orderedIds = preferences
          .map((item) => int.tryParse(
                item['departmentId']?.toString() ?? '',
              ))
          .whereType<int>()
          .toList();

      // Every department must appear exactly once.
      final allDepartmentsLoaded =
          orderedIds.length == departments.length &&
          orderedIds.toSet().length == departments.length &&
          departments.every(
            (department) => orderedIds.contains(department.id),
          );

      if (!allDepartmentsLoaded) {
        throw Exception(
          'The confirmed preference list does not match the available departments.',
        );
      }

      emit(
        state.copyWith(
          status: EditPreferencesStatus.success,
          departments: departments,
          departmentOrderIds: List.unmodifiable(orderedIds),
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: EditPreferencesStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  // Change the order locally.
  void reorderDepartments(int oldIndex, int newIndex) {
    if (state.status != EditPreferencesStatus.success) return;

    final updatedIds = List<int>.of(state.departmentOrderIds);

    if (oldIndex < 0 ||
        oldIndex >= updatedIds.length ||
        newIndex < 0 ||
        newIndex >= updatedIds.length) {
      return;
    }

    if (oldIndex == newIndex) return;

    final movedId = updatedIds.removeAt(oldIndex);
    updatedIds.insert(newIndex, movedId);

    emit(
      state.copyWith(
        departmentOrderIds: List.unmodifiable(updatedIds),
      ),
    );
  }

  // Save the updated confirmed preferences.
  Future<void> updatePreferences() async {
    if (state.status == EditPreferencesStatus.updating) return;

    if (state.departmentOrderIds.length != state.departments.length ||
        state.departmentOrderIds.toSet().length !=
            state.departments.length) {
      emit(
        state.copyWith(
          status: EditPreferencesStatus.failure,
          errorMessage: 'Please make sure all departments are ranked.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: EditPreferencesStatus.updating,
        clearError: true,
      ),
    );

    try {
      await _preferencesService.updateMyPreferences(
        state.departmentOrderIds,
      );

      emit(
        state.copyWith(
          status: EditPreferencesStatus.updateSuccess,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: EditPreferencesStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
