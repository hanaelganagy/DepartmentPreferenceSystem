import '../models/registration_model.dart';

abstract class RegistrationState {}

class RegistrationInitial extends RegistrationState {}

class RegistrationLoading extends RegistrationState {}

class RegistrationLoaded extends RegistrationState {
  final RegistrationModel registration;
  final String? message;

  RegistrationLoaded(this.registration, {this.message});
}

class RegistrationActionLoading extends RegistrationState {
  final RegistrationModel registration;

  RegistrationActionLoading(this.registration);
}

class RegistrationFailure extends RegistrationState {
  final String message;
  final RegistrationModel? registration;

  RegistrationFailure(this.message, {this.registration});
}
