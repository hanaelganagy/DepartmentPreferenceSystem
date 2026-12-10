
import 'package:student_app/features/application/data/models/application_model.dart';

enum PreferencesStatus {
  initial,
  loading,
  success,
  draftSaved,
  draftLoaded,
  confirmed,
  failure,
}

class PreferencesState {
  final PreferencesStatus status;
  final String? errorMessage;
  final dynamic draftData;
  final ApplicationModel? applicationData;

  const PreferencesState({
    this.status = PreferencesStatus.initial,
    this.errorMessage,
    this.draftData,
    this.applicationData,
  });

  PreferencesState copyWith({
    PreferencesStatus? status,
    String? errorMessage,
    bool clearError = false,
    dynamic draftData,
    ApplicationModel? applicationData,
    bool clearApplication = false,
  }) {
    return PreferencesState(
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      draftData: draftData ?? this.draftData,
      applicationData: clearApplication
          ? null
          : applicationData ?? this.applicationData,
    );
  }
}
