import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/dashboard_repository.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository _repository;

  DashboardCubit(this._repository) : super(DashboardInitial());

  Future<void> loadDashboard() async {
    if (state is DashboardLoading) return;

    emit(DashboardLoading());

    try {
      final departments = await _repository.getDepartments();

      if (isClosed) return;

      emit(DashboardLoaded(departments: departments));
    } catch (error) {
      if (isClosed) return;

      String message = 'Unable to load dashboard data.';

      if (error is DioException) {
        final data = error.response?.data;

        if (error.response?.statusCode == 401) {
          message = 'Your session has expired. Please sign in again.';
        } else if (data is Map && data['message'] is String) {
          message = data['message'] as String;
        }
      }

      emit(DashboardFailure(message));
    }
  }
}
