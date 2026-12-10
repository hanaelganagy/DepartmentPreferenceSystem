import 'package:admin_dashboard/features/applications/data/repository/application_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'application_state.dart';

class ApplicationCubit extends Cubit<ApplicationState> {
  final ApplicationRepository _repository;

  ApplicationCubit(this._repository) : super(ApplicationInitial());

  Future<void> getApplications() async {
    if (state is ApplicationLoading) return;

    emit(ApplicationLoading());

    try {
      final applications = await _repository.getApplications();

      if (isClosed) return;

      emit(ApplicationLoaded(applications));
    } on DioException catch (e) {
      if (isClosed) return;

      if (e.response?.statusCode == 401) {
        emit(
          ApplicationFailure(
            'Your session has expired. Please sign in again.',
          ),
        );
      } else {
        emit(
          ApplicationFailure(
            'Unable to load applications. Please try again.',
          ),
        );
      }
    } catch (_) {
      if (isClosed) return;

      emit(
        ApplicationFailure(
          'Something went wrong. Please try again.',
        ),
      );
    }
  }
}