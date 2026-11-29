import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import 'package:student_app/core/storage/token_storage.dart';

import '../repository/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit(this.repository) : super(AuthInitial());

  // Request OTP
  Future<void> requestOtp(String email) async {
    if (isClosed || state is RequestOtpLoading || state is VerifyOtpLoading) {
      return;
    }

    emit(RequestOtpLoading());

    try {
      await repository.requestOtp(email);

      if (isClosed) return;

      emit(RequestOtpSuccess());
    } catch (e) {
      if (isClosed) return;

      emit(RequestOtpError(getErrorMessage(e)));
    }
  }

  // Verify OTP
  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    if (isClosed || state is RequestOtpLoading || state is VerifyOtpLoading) {
      return;
    }

    emit(VerifyOtpLoading());

    try {
      final response = await repository.verifyOtp(
        email: email,
        otpCode: otpCode,
      );

      if (isClosed) return;

      // Validate token
      if (response.token.trim().isEmpty) {
        emit(VerifyOtpError('Invalid authentication response.'));
        return;
      }

      // Save token securely
      try {
        await TokenStorage.saveToken(response.token);
      } catch (e) {
        if (isClosed) return;

        emit(
          VerifyOtpError('Unable to save your session. Please sign in again.'),
        );
        return;
      }

      if (isClosed) return;

      emit(VerifyOtpSuccess(response));
    } catch (e) {
      if (isClosed) return;

      emit(VerifyOtpError(getErrorMessage(e)));
    }
  }

  // Handle API Errors
  String getErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map &&
          data['message'] is String &&
          (data['message'] as String).trim().isNotEmpty) {
        return data['message'] as String;
      }

      if (error.type == DioExceptionType.connectionError) {
        return 'Unable to connect. Check your internet connection.';
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Connection timeout. Please try again.';
      }
    }

    return 'Something went wrong. Please try again.';
  }
}
