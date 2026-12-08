import 'package:student_app/features/home/models/registration_status_model.dart';
import '../../data/models/application_model.dart';

enum ApplicationStatus {
  initial,
  loading,
  success,
  failure,
}

class ApplicationState {
  final ApplicationStatus status;
  final ApplicationModel? application;
  final RegistrationStatusModel? registrationStatus;
  final String? errorMessage;

  const ApplicationState({
    this.status = ApplicationStatus.initial,
    this.application,
    this.registrationStatus,
    this.errorMessage,
  });

  ApplicationState copyWith({
    ApplicationStatus? status,
    ApplicationModel? application,
    RegistrationStatusModel? registrationStatus,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ApplicationState(
      status: status ?? this.status,
      application: application ?? this.application,
      registrationStatus: registrationStatus ?? this.registrationStatus,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
