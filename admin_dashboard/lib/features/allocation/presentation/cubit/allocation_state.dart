enum AllocationOperation { preview, results, run, publish }

abstract class AllocationState {}

class AllocationInitial extends AllocationState {}

class AllocationLoading extends AllocationState {
  final AllocationOperation operation;

  AllocationLoading({this.operation = AllocationOperation.preview});
}

class AllocationLoaded extends AllocationState {
  final AllocationOperation? operation;
  final String? message;

  AllocationLoaded({this.operation, this.message});
}

class AllocationFailure extends AllocationState {
  final String message;
  final AllocationOperation? operation;

  AllocationFailure(this.message, {this.operation});
}
