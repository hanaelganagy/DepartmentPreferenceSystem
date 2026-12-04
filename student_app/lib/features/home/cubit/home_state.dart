import '../models/registration_status_model.dart';
import '../models/application_status.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeSuccess extends HomeState {
  final RegistrationStatusModel? registrationStatus;
  final ApplicationStatus? applicationStatus;

  final String? registrationError;
  final String? applicationError;

  HomeSuccess({
    this.registrationStatus,
    this.applicationStatus,
    this.registrationError,
    this.applicationError,
  });
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}
