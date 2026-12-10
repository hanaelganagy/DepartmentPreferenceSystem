import 'package:admin_dashboard/features/applications/data/models/application_model.dart';

abstract class ApplicationState {}

class ApplicationInitial extends ApplicationState {}

class ApplicationLoading extends ApplicationState {}

class ApplicationLoaded extends ApplicationState {
  final List<ApplicationModel> applications;

  ApplicationLoaded(this.applications);
}

class ApplicationFailure extends ApplicationState {
  final String message;

  ApplicationFailure(this.message);
}