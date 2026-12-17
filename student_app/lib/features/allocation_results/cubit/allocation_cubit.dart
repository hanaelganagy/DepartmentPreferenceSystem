import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/allocation_repository.dart';
import 'allocation_state.dart';

class AllocationCubit extends Cubit<AllocationState> {
  final AllocationRepository _repository;

  AllocationCubit(this._repository) : super(AllocationInitial());

  Future<void> loadMyAllocation() async {
    if (state is AllocationLoading) return;

    emit(AllocationLoading());

    try {
      final result = await _repository.getMyAllocation();
      emit(AllocationPublished(result));
    } on AllocationNotPublishedException {
      emit(AllocationNotPublished());
    } catch (error) {
      debugPrint('[Allocation] Error: $error');

      String message = 'Unable to load your allocation result.';

      if (error is DioException) {
        if (error.response?.statusCode == 401) {
          message = 'Your session has expired. Please sign in again.';
        } else {
          final data = error.response?.data;
          if (data is Map && data['message'] is String) {
            message = data['message'] as String;
          }
        }
      }

      emit(AllocationFailure(message));
    }
  }
}
