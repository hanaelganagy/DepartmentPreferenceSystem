import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import '../models/registration_status_model.dart';
import '../models/application_status.dart';
import '../repository/home_repository.dart';

import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final HomeRepository repository;

  HomeCubit(this.repository) : super(HomeInitial());

  Future<void> getHomeData() async {
    if (isClosed || state is HomeLoading) return;

    emit(HomeLoading());

    RegistrationStatusModel? registrationStatus;
    ApplicationStatus? applicationStatus;

    String? registrationError;
    String? applicationError;

    // Load registration status
    try {
      registrationStatus = await repository.getRegistrationStatus();
    } catch (e) {
      registrationError = 'Unable to load registration status.';
    }

    if (isClosed) return;

    // Load application status
    try {
      applicationStatus = await repository.getApplicationStatus();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        applicationError =
            'Your session has expired or is invalid. Please sign in again.';
      } else {
        applicationError = 'Unable to load application progress.';
      }
    } catch (e) {
      applicationError = 'Unable to load application progress.';
    }

    if (isClosed) return;

    // Both requests failed
    if (registrationStatus == null && applicationStatus == null) {
      emit(
        HomeError(
          applicationError ?? registrationError ?? 'Unable to load home data.',
        ),
      );

      return;
    }

    // Full or partial success
    emit(
      HomeSuccess(
        registrationStatus: registrationStatus,
        applicationStatus: applicationStatus,
        registrationError: registrationError,
        applicationError: applicationError,
      ),
    );
  }
}
