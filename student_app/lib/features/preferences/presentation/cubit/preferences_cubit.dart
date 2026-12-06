import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/preferences_service.dart';
import 'preferences_state.dart';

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
}
