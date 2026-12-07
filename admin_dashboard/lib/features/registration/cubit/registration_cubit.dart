import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/registration_model.dart';
import '../repository/registration_repository.dart';
import 'registration_state.dart';

class RegistrationCubit extends Cubit<RegistrationState> {
  final RegistrationRepository _repository;

  RegistrationCubit(this._repository) : super(RegistrationInitial());

  RegistrationModel? _registration;

  Future<void> getStatus() async {
    if (state is RegistrationLoading || state is RegistrationActionLoading) {
      return;
    }

    emit(RegistrationLoading());

    try {
      final registration = await _repository.getStatus();

      if (isClosed) return;

      _registration = registration;

      emit(RegistrationLoaded(registration));
    } catch (e) {
      if (isClosed) return;

      emit(RegistrationFailure(_getErrorMessage(e)));
    }
  }

  Future<void> closeRegistration() async {
    await _performAction(() => _repository.closeRegistration());
  }

  Future<void> reopenRegistration(int days) async {
    if (days <= 0) return;

    await _performAction(() => _repository.reopenRegistration(days));
  }

  Future<void> createNewBatch(int days) async {
    if (days <= 0) return;

    await _performAction(() => _repository.createNewBatch(days));
  }

  Future<void> _performAction(Future<String> Function() action) async {
    if (state is! RegistrationLoaded || _registration == null) {
      return;
    }

    final previousRegistration = _registration!;

    emit(RegistrationActionLoading(previousRegistration));

    String message;

    try {
      message = await action();
    } catch (e) {
      if (isClosed) return;

      emit(
        RegistrationFailure(
          _getErrorMessage(e),
          registration: previousRegistration,
        ),
      );

      return;
    }

    if (isClosed) return;

    // Refresh the actual registration status.
    try {
      final registration = await _repository.getStatus();

      if (isClosed) return;

      _registration = registration;

      emit(RegistrationLoaded(registration, message: message));
    } catch (_) {
      if (isClosed) return;

      _registration = null;

      emit(
        RegistrationFailure(
          '$message Unable to refresh registration status. '
          'Please refresh before performing another action.',
        ),
      );
    }
  }

  String _getErrorMessage(Object error) {
    if (error is DioException) {
      if (error.response?.statusCode == 401) {
        return 'Your session has expired. Please sign in again.';
      }

      final data = error.response?.data;

      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }

      return 'Unable to complete the request. Please try again.';
    }

    return 'Something went wrong. Please try again.';
  }
}
