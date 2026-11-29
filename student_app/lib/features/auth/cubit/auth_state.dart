import '../models/auth_response_model.dart';

abstract class AuthState {}

// Initial State
class AuthInitial extends AuthState {}

// Request OTP States
class RequestOtpLoading extends AuthState {}

class RequestOtpSuccess extends AuthState {}

class RequestOtpError extends AuthState {
  final String message;

  RequestOtpError(this.message);
}

// Verify OTP States
class VerifyOtpLoading extends AuthState {}

class VerifyOtpSuccess extends AuthState {
  final AuthResponseModel response;

  VerifyOtpSuccess(this.response);
}

class VerifyOtpError extends AuthState {
  final String message;

  VerifyOtpError(this.message);
}
