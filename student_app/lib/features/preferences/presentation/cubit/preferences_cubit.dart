import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/preferences_service.dart';
import 'preferences_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class PreferencesCubit extends Cubit<PreferencesState> {
  final PreferencesService _preferencesService;
  bool _reviewAfterSave = false;
  bool get reviewAfterSave => _reviewAfterSave;

  PreferencesCubit({required PreferencesService preferencesService})
    : _preferencesService = preferencesService,
      super(const PreferencesState());

  Future<void> saveDraft(
    List<int> departmentIds, {
    bool reviewAfterSave = false,
  }) async {
    _reviewAfterSave = reviewAfterSave;
    if (state.status == PreferencesStatus.loading) return;

    emit(state.copyWith(status: PreferencesStatus.loading, clearError: true));

    try {
      await _preferencesService.saveDraft(departmentIds);

      emit(state.copyWith(status: PreferencesStatus.draftSaved));
    } catch (error) {
      emit(
        state.copyWith(
          status: PreferencesStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> getDraft() async {
    emit(state.copyWith(status: PreferencesStatus.loading, clearError: true));

    try {
      final result = await _preferencesService.getDraft();

      emit(
        state.copyWith(
          status: PreferencesStatus.draftLoaded,
          draftData: result,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: PreferencesStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> confirmPreferences() async {
    if (state.status == PreferencesStatus.loading) return;

    emit(state.copyWith(status: PreferencesStatus.loading, clearError: true));

    try {
      await _preferencesService.confirmPreferences();

      emit(state.copyWith(status: PreferencesStatus.confirmed));
    } on DioException catch (error) {
      final responseMessage = error.response?.data is Map
          ? error.response?.data['message']?.toString()
          : null;

      debugPrint('CONFIRM STATUS: ${error.response?.statusCode}');
      debugPrint('CONFIRM RESPONSE: ${error.response?.data}');

      // The backend confirms that this account was already submitted.
      if (error.response?.statusCode == 400 &&
          responseMessage == 'You have already confirmed your preferences.') {
        emit(state.copyWith(status: PreferencesStatus.confirmed));
        return;
      }

      emit(
        state.copyWith(
          status: PreferencesStatus.failure,
          errorMessage: responseMessage ?? error.message ?? error.toString(),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: PreferencesStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
