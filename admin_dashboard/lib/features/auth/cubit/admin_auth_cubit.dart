import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/admin_auth_repository.dart';
import 'admin_auth_state.dart';

class AdminAuthCubit extends Cubit<AdminAuthState> {
  final AdminAuthRepository _repository;

  AdminAuthCubit(this._repository) : super(AdminAuthInitial());

  Future<void> login({required String email, required String password}) async {
    if (state is AdminAuthLoading) return;

    emit(AdminAuthLoading());

    try {
      final auth = await _repository.login(email: email, password: password);

      if (isClosed) return;

      emit(AdminAuthSuccess(auth));
    } on DioException catch (e) {
      if (isClosed) return;

      final statusCode = e.response?.statusCode;

      if (statusCode == 401) {
        emit(AdminAuthFailure('Invalid email or password.'));
      } else {
        emit(AdminAuthFailure('Unable to sign in. Please try again.'));
      }
    } catch (_) {
      if (isClosed) return;

      emit(AdminAuthFailure('Something went wrong. Please try again.'));
    }
  }

  void logout() {
    _repository.logout();
    emit(AdminAuthInitial());
  }
}
