import '../models/college_model.dart';

abstract class CollegeState {}

class CollegeInitial extends CollegeState {}

class CollegeLoading extends CollegeState {}

class CollegeSuccess extends CollegeState {
  final List<CollegeModel> colleges;

  CollegeSuccess(this.colleges);
}

class CollegeError extends CollegeState {
  final String message;

  CollegeError(this.message);
}
