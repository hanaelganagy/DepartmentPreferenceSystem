import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/college_repository.dart';
import 'college_state.dart';

class CollegeCubit extends Cubit<CollegeState> {
  final CollegeRepository repository;

  CollegeCubit(this.repository) : super(CollegeInitial());

  Future<void> getColleges() async {
    emit(CollegeLoading());

    try {
      final colleges = await repository.getColleges();

      if (isClosed) return;

      emit(CollegeSuccess(colleges));
    } catch (e) {
      if (isClosed) return;

      emit(CollegeError('Failed to load colleges. Please try again.'));
    }
  }
}
