import 'package:admin_dashboard/features/results/data/repository/results_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:admin_dashboard/features/results/presentation/cubit/results_state.dart';

class ResultsCubit extends Cubit<ResultsState> {
  final ResultsRepository _repository;

  ResultsCubit(this._repository) : super(ResultsInitial());

  Future<void> getResults() async {
    emit(ResultsLoading());

    try {
      final response = await _repository.getResults();
      emit(ResultsLoaded(response));
    } catch (e) {
      emit(ResultsFailure(_getErrorMessage(e)));
    }
  }

  String _getErrorMessage(Object error) {
    return error.toString();
  }
}
