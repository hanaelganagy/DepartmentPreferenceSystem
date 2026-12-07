import '../models/admin_auth_model.dart';

abstract class AdminAuthState {}

class AdminAuthInitial extends AdminAuthState {}

class AdminAuthLoading extends AdminAuthState {}

class AdminAuthSuccess extends AdminAuthState {
  final AdminAuthModel auth;

  AdminAuthSuccess(this.auth);
}

class AdminAuthFailure extends AdminAuthState {
  final String message;

  AdminAuthFailure(this.message);
}
