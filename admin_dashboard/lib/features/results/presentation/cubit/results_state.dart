import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';

abstract class ResultsState {}

class ResultsInitial extends ResultsState {}

class ResultsLoading extends ResultsState {}

class ResultsLoaded extends ResultsState {
  final AllocationResultsResponse response;

  ResultsLoaded(this.response);
}

class ResultsFailure extends ResultsState {
  final String message;

  ResultsFailure(this.message);
}
