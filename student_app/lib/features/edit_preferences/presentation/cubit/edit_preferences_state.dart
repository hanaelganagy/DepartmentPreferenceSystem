
import 'package:student_app/features/departments/data/models/department_model.dart';

enum EditPreferencesStatus {
  initial,
  loading,
  success,
  updating,
  updateSuccess,
  failure,
}

class EditPreferencesState {
  final EditPreferencesStatus status;
  final List<Department> departments;
  final List<int> departmentOrderIds;
  final String? errorMessage;

  const EditPreferencesState({
    this.status = EditPreferencesStatus.initial,
    this.departments = const [],
    this.departmentOrderIds = const [],
    this.errorMessage,
  });

  EditPreferencesState copyWith({
    EditPreferencesStatus? status,
    List<Department>? departments,
    List<int>? departmentOrderIds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EditPreferencesState(
      status: status ?? this.status,
      departments: departments ?? this.departments,
      departmentOrderIds: departmentOrderIds ?? this.departmentOrderIds,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
