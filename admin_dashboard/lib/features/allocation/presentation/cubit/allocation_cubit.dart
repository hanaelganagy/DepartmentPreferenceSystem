import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:admin_dashboard/features/allocation/data/repository/allocation_repository.dart';
import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';

import 'allocation_state.dart';

class AllocationCubit extends Cubit<AllocationState> {
  final AllocationRepository _repository;

  AllocationCubit(this._repository) : super(AllocationInitial());

  AllocationPreviewResponse? preview;
  AllocationResultsResponse? results;

  String? actionMessage;

  bool hasSuccessfulAllocation = false;
  bool isPublished = false;

  Future<void> getPreview() async {
    if (state is AllocationLoading) return;

    emit(AllocationLoading(operation: AllocationOperation.preview));

    try {
      preview = await _repository.getPreview();

      // وجود Preview يعني أن هناك Round موجودة بالفعل.
      hasSuccessfulAllocation = true;

      emit(AllocationLoaded(operation: AllocationOperation.preview));
    } catch (e) {
      preview = null;

      emit(
        AllocationFailure(e.toString(), operation: AllocationOperation.preview),
      );
    }
  }

  Future<void> getResults() async {
    if (state is AllocationLoading) return;

    emit(AllocationLoading(operation: AllocationOperation.results));

    try {
      results = await _repository.getResults();

      emit(AllocationLoaded(operation: AllocationOperation.results));
    } catch (e) {
      emit(
        AllocationFailure(e.toString(), operation: AllocationOperation.results),
      );
    }
  }

  Future<void> runAllocation() async {
    if (state is AllocationLoading) return;

    emit(AllocationLoading(operation: AllocationOperation.run));

    actionMessage = null;

    try {
      final response = await _repository.runAllocation();

      hasSuccessfulAllocation = true;
      isPublished = false;
      actionMessage = response.message;

      preview = null;
      results = null;

      try {
        preview = await _repository.getPreview();
      } catch (e) {
        emit(
          AllocationFailure(
            'Allocation completed successfully, but preview could not be loaded: $e',
            operation: AllocationOperation.preview,
          ),
        );
        return;
      }

      emit(
        AllocationLoaded(
          operation: AllocationOperation.run,
          message: response.message,
        ),
      );
    } catch (e) {
      emit(AllocationFailure(e.toString(), operation: AllocationOperation.run));
    }
  }

  Future<void> publishResults() async {
    if (state is AllocationLoading) return;

    if (!hasSuccessfulAllocation) {
      emit(
        AllocationFailure(
          'Please run allocation before publishing results.',
          operation: AllocationOperation.publish,
        ),
      );
      return;
    }

    if (isPublished) return;

    emit(AllocationLoading(operation: AllocationOperation.publish));

    actionMessage = null;

    try {
      final response = await _repository.publishResults();

      isPublished = true;
      actionMessage = response.message;

      emit(
        AllocationLoaded(
          operation: AllocationOperation.publish,
          message: response.message,
        ),
      );
    } catch (e) {
      emit(
        AllocationFailure(e.toString(), operation: AllocationOperation.publish),
      );
    }
  }
}
