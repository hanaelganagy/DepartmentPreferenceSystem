import '../models/student_model.dart';

abstract class StudentsState {}

class StudentsInitial extends StudentsState {}

class StudentsLoading extends StudentsState {}

class StudentsLoaded extends StudentsState {
  final List<StudentModel> students;

  StudentsLoaded(this.students);
}

class StudentsFailure extends StudentsState {
  final String message;

  StudentsFailure(this.message);
}

class StudentsLocked extends StudentsState {
  final String message;

  StudentsLocked(this.message);
}
