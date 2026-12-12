import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/dashboard_repository.dart';
import '../models/department_model.dart';
import 'dashboard_state.dart';

import '../../students/repository/students_repository.dart';
import '../../applications/data/repository/application_repository.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository _dashboardRepository;
  final StudentsRepository _studentsRepository;
  final ApplicationRepository _applicationRepository;

  DashboardCubit(
    this._dashboardRepository,
    this._studentsRepository,
    this._applicationRepository,
  ) : super(DashboardInitial());

  Future<List<T>?> _loadOptionalList<T>(
    Future<List<T>> Function() request, {
    required String label,
  }) async {
    try {
      return await request();
    } on DioException catch (e) {
      final status = e.response?.statusCode;

      debugPrint('[Dashboard] $label error: $status');
      debugPrint('[Dashboard] $label URL: ${e.requestOptions.uri}');
      debugPrint('[Dashboard] $label response: ${e.response?.data}');

      if (status == 400 || status == 403 || status == 404) {
        return null;
      }

      rethrow;
    }
  }

  Future<void> loadDashboard({bool isBatchClosed = false}) async {
    if (state is DashboardLoading) return;

    emit(DashboardLoading());

    try {
      debugPrint('[Dashboard] ==============================');
      debugPrint('[Dashboard] loadDashboard(isBatchClosed=$isBatchClosed)');

      // 1) Statistics
      debugPrint('[Dashboard] Loading statistics...');
      final stats = await _dashboardRepository.getDashboardStats();

      // 2) Capacity
      debugPrint('[Dashboard] Loading capacity...');
      final capacity = await _dashboardRepository.getDashboardCapacity();
      debugPrint('[Dashboard] Capacity loaded: ${capacity.totalSeats}');

      // 3) Departments
      debugPrint('[Dashboard] Loading departments...');
      final departments = await _loadOptionalList<DepartmentModel>(
        () => _dashboardRepository.getDepartments(),
        label: 'Departments',
      );

      // 4) Applications
      int? totalApplications;

      // الـ Confirmed بيظهر دايماً لأنه جاي من الـ Dashboard API
      final submittedApplications = stats.confirmed;

      if (isBatchClosed) {
        debugPrint('[Dashboard] Batch is CLOSED → loading applications...');
        final applications = await _loadOptionalList<dynamic>(
          () => _applicationRepository.getApplications(),
          label: 'Applications',
        );
        totalApplications = applications?.length;
      }

      emit(
        DashboardLoaded(
          departments: departments ?? <DepartmentModel>[],
          departmentsUnavailable: departments == null,
          totalStudents: stats.totalStudents,
          totalApplications: totalApplications,
          submittedApplications: submittedApplications,
          drafts: stats.drafts,
          notStarted: stats.notStarted,
          capacity: capacity,
        ),
      );
    } catch (error) {
      if (error is DioException) {
        debugPrint('========== DASHBOARD API ERROR ==========');
        debugPrint('URL: ${error.requestOptions.uri}');
        debugPrint('STATUS: ${error.response?.statusCode}');
        debugPrint('RESPONSE: ${error.response?.data}');
        debugPrint('==========================================');
      }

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
