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

  // Edit deadline information
  final String editDurationText;
  final Duration remainingTime;
  final bool hasEditDeadline;
  final bool editPeriodEnded;

  const ApplicationState({
    this.status = ApplicationStatus.initial,
    this.application,
    this.registrationStatus,
    this.errorMessage,
    this.editDurationText = 'Not available',
    this.remainingTime = Duration.zero,
    this.hasEditDeadline = false,
    this.editPeriodEnded = false,
  });

  ApplicationState copyWith({
    ApplicationStatus? status,
    ApplicationModel? application,
    RegistrationStatusModel? registrationStatus,
    String? errorMessage,
    bool clearError = false,
    String? editDurationText,
    Duration? remainingTime,
    bool? hasEditDeadline,
    bool? editPeriodEnded,
  }) {
    return ApplicationState(
      status: status ?? this.status,
      application: application ?? this.application,
      registrationStatus: registrationStatus ?? this.registrationStatus,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      editDurationText: editDurationText ?? this.editDurationText,
      remainingTime: remainingTime ?? this.remainingTime,
      hasEditDeadline: hasEditDeadline ?? this.hasEditDeadline,
      editPeriodEnded: editPeriodEnded ?? this.editPeriodEnded,
    );
  }
}