import '../models/allocation_result_model.dart';

abstract class AllocationState {}

class AllocationInitial extends AllocationState {}

class AllocationLoading extends AllocationState {}

/// 200 OK — النتيجة ظهرت
class AllocationPublished extends AllocationState {
  final AllocationResultModel result;
  AllocationPublished(this.result);
}

/// 404 — النتيجة لسه ما اتنشرتش
class AllocationNotPublished extends AllocationState {}

/// أي error تاني (401, 500, network)
class AllocationFailure extends AllocationState {
  final String message;
  AllocationFailure(this.message);
}
