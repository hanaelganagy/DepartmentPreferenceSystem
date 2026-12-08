import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/features/home/models/registration_status_model.dart';

import '../../data/models/application_model.dart';
import '../../data/services/application_service.dart';
import 'application_state.dart';

class ApplicationCubit extends Cubit<ApplicationState> {
  final ApplicationService _applicationService;

  Timer? _editTimer;

  ApplicationCubit({required ApplicationService applicationService})
    : _applicationService = applicationService,
      super(const ApplicationState());

  Future<void> loadApplication() async {
    emit(state.copyWith(status: ApplicationStatus.loading, clearError: true));

    try {
      final responses = await Future.wait([
        _applicationService.getMyApplication(),
        _applicationService.getRegistrationStatus(),
      ]);

      final applicationResponse = responses[0];
      final registrationResponse = responses[1];

      debugPrint('MY APPLICATION RESPONSE: $applicationResponse');
      debugPrint('REGISTRATION STATUS RESPONSE: $registrationResponse');

      if (applicationResponse is! Map || registrationResponse is! Map) {
        throw Exception('Invalid API response');
      }

      final application = ApplicationModel.fromJson(
        Map<String, dynamic>.from(applicationResponse),
      );

      final registrationStatus = RegistrationStatusModel.fromJson(
        Map<String, dynamic>.from(registrationResponse),
      );

      emit(
        state.copyWith(
          status: ApplicationStatus.success,
          application: application,
          registrationStatus: registrationStatus,
          clearError: true,
        ),
      );

      startEditCountdown(application);
    } catch (error, stackTrace) {
      debugPrint('LOAD APPLICATION ERROR: $error');
      debugPrint('$stackTrace');

      _editTimer?.cancel();

      emit(
        state.copyWith(
          status: ApplicationStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  // Call this when application data is already available,
  // for example after confirming preferences.
  void startEditCountdown(ApplicationModel application) {
    _editTimer?.cancel();

    final submittedAt = application.submittedAt;
    final editDeadline = application.editDeadline;

    if (editDeadline == null) {
      emit(
        state.copyWith(
          application: application,
          editDurationText: 'Not available',
          remainingTime: Duration.zero,
          hasEditDeadline: false,
          editPeriodEnded: false,
        ),
      );
      return;
    }

    final editDuration = submittedAt == null
        ? 'Not available'
        : _formatEditDuration(editDeadline.difference(submittedAt));

    final remaining = editDeadline.difference(DateTime.now());

    emit(
      state.copyWith(
        application: application,
        editDurationText: editDuration,
        hasEditDeadline: true,
        remainingTime: remaining.isNegative ? Duration.zero : remaining,
        editPeriodEnded:
            !remaining.isNegative && remaining == Duration.zero ||
            remaining.isNegative,
      ),
    );

    if (remaining <= Duration.zero) return;

    _editTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateRemainingTime(editDeadline),
    );
  }

  void _updateRemainingTime(DateTime deadline) {
    final remaining = deadline.difference(DateTime.now());

    if (remaining <= Duration.zero) {
      _editTimer?.cancel();

      emit(state.copyWith(remainingTime: Duration.zero, editPeriodEnded: true));
      return;
    }

    emit(state.copyWith(remainingTime: remaining, editPeriodEnded: false));
  }

  String _formatEditDuration(Duration duration) {
    if (duration <= Duration.zero) return 'Not available';

    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);

    final parts = <String>[];

    if (days > 0) {
      parts.add('$days ${days == 1 ? 'day' : 'days'}');
    }

    if (hours > 0) {
      parts.add('$hours ${hours == 1 ? 'hour' : 'hours'}');
    }

    if (minutes > 0) {
      parts.add('$minutes ${minutes == 1 ? 'minute' : 'minutes'}');
    }

    if (parts.isEmpty) return 'Less than a minute';

    return parts.join(' ');
  }

  String formatRemainingTime(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  @override
  Future<void> close() {
    _editTimer?.cancel();
    return super.close();
  }

  Future<ApplicationModel?> checkConfirmedApplication() async {
    try {
      final response = await _applicationService.getMyApplication();

      if (response is! Map) {
        throw Exception('Invalid application response');
      }

      return ApplicationModel.fromJson(Map<String, dynamic>.from(response));
    } on DioException catch (error) {
      final data = error.response?.data;

      final message = data is Map ? data['message']?.toString() : null;

      if (message == 'No confirmed application found.') {
        return null;
      }

      rethrow;
    }
  }
}
