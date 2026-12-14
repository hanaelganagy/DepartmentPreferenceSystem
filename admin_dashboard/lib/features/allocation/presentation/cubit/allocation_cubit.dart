import 'package:dio/dio.dart';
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

  bool get isPublished => preview?.status == 2;

  Future<void> getPreview() async {
    if (state is AllocationLoading) return;

    emit(AllocationLoading(operation: AllocationOperation.preview));

    try {
      preview = await _repository.getPreview();
      hasSuccessfulAllocation = true;

      emit(AllocationLoaded(operation: AllocationOperation.preview));
    } catch (e) {
      preview = null;
      hasSuccessfulAllocation = false;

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

      actionMessage = response.message;

      // Read the updated publication status from Backend.
      preview = await _repository.getPreview();

      emit(
        AllocationLoaded(
          operation: AllocationOperation.publish,
          message: response.message,
        ),
      );
    } on DioException catch (e) {
      final responseData = e.response?.data;

      final message = responseData is Map
          ? responseData['message']?.toString()
          : null;

      if (message?.toLowerCase().contains('already published') == true) {
        try {
          preview = await _repository.getPreview();

          emit(
            AllocationLoaded(
              operation: AllocationOperation.publish,
              message: 'Results are already published.',
            ),
          );
        } catch (refreshError) {
          emit(
            AllocationFailure(
              'Results are already published, but could not refresh their status: $refreshError',
              operation: AllocationOperation.publish,
            ),
          );
        }
        return;
      }

      emit(
        AllocationFailure(
          message ?? e.message ?? 'Failed to publish results.',
          operation: AllocationOperation.publish,
        ),
      );
    } catch (e) {
      emit(
        AllocationFailure(e.toString(), operation: AllocationOperation.publish),
      );
    }
  }
}
