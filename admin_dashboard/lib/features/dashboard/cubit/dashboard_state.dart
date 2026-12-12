import '../models/department_model.dart';
import '../models/dashboard_capacity_model.dart';

abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final List<DepartmentModel> departments;
  final int? totalStudents;
  final int? totalApplications;
  final int? submittedApplications;
  final int? drafts;
  final int? notStarted;
  final DashboardCapacityModel? capacity;
  final bool departmentsUnavailable;

  DashboardLoaded({
    required this.departments,
    required this.totalStudents,
    required this.totalApplications,
    required this.submittedApplications,
    this.drafts,
    this.notStarted,
    this.capacity,
    this.departmentsUnavailable = false,
  });
}

class DashboardFailure extends DashboardState {
  final String message;

  DashboardFailure(this.message);
}
