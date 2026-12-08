enum PreferencesStatus {
  initial,
  loading,
  success,
  draftSaved,
  draftLoaded,
  confirmed,
  failure,
}

class PreferencesState {
  final PreferencesStatus status;
  final String? errorMessage;
  final dynamic draftData;

  const PreferencesState({
    this.status = PreferencesStatus.initial,
    this.errorMessage,
    this.draftData,
  });

  PreferencesState copyWith({
    PreferencesStatus? status,
    String? errorMessage,
    bool clearError = false,
    dynamic draftData,
  }) {
    return PreferencesState(
      status: status ?? this.status,
      errorMessage:
          clearError ? null : errorMessage ?? this.errorMessage,
      draftData: draftData ?? this.draftData,
    );
  }
}
