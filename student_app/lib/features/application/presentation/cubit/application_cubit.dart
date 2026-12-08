import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/features/home/models/registration_status_model.dart';

import '../../data/models/application_model.dart';
import '../../data/services/application_service.dart';
import 'application_state.dart';

class ApplicationCubit extends Cubit<ApplicationState> {
  final ApplicationService _applicationService;

  ApplicationCubit({
    required ApplicationService applicationService,
  })  : _applicationService = applicationService,
        super(const ApplicationState());

  Future<void> loadApplication() async {
    emit(
      state.copyWith(
        status: ApplicationStatus.loading,
        clearError: true,
      ),
    );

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
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('LOAD APPLICATION ERROR: $error');
      debugPrint('$stackTrace');

      emit(
        state.copyWith(
          status: ApplicationStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
