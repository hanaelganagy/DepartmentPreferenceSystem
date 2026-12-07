import '../models/department_model.dart';

abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final List<DepartmentModel> departments;

  DashboardLoaded({required this.departments});
}

class DashboardFailure extends DashboardState {
  final String message;

  DashboardFailure(this.message);
}
