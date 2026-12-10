import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/student_model.dart';
import '../repository/students_repository.dart';
import 'students_state.dart';

class StudentsCubit extends Cubit<StudentsState> {
  final StudentsRepository _repository;

  StudentsCubit(this._repository) : super(StudentsInitial());

  // The original list received from the API.
  List<StudentModel> _allStudents = [];

  // Current search and filter values.
  String _searchQuery = '';
  String? _selectedStatus;

  bool _hasLoadedStudents = false;
  int _requestId = 0;

  // Fetch students from the API.
  Future<void> getStudents() async {
    await _fetchStudents();
  }

  // Search locally without calling the API.
  Future<void> searchStudents(String query) async {
    _searchQuery = query.trim();
    _applyFilters();
  }

  // Filter locally without calling the API.
  Future<void> filterStudents(String? status) async {
    _selectedStatus = status;
    _applyFilters();
  }

  // Fetch the original students list only.
  Future<void> _fetchStudents() async {
    final currentRequestId = ++_requestId;

    emit(StudentsLoading());

    try {
      // No search or status parameters are sent to the API.
      final students = await _repository.getStudents();

      if (isClosed || currentRequestId != _requestId) return;

      _allStudents = students;
      _hasLoadedStudents = true;

      _applyFilters();
    } catch (e) {
      if (isClosed || currentRequestId != _requestId) return;

      if (e is DioException && e.response?.statusCode == 400) {
        emit(
          StudentsLocked(
            'Registration is still open. '
            'You must close it to view the locked data.',
          ),
        );
        return;
      }

      emit(StudentsFailure(_getErrorMessage(e)));
    }
  }

  // Apply search and status filters to the cached list.
  void _applyFilters() {
    if (isClosed || !_hasLoadedStudents) return;

    final query = _searchQuery.toLowerCase();

    final filteredStudents = _allStudents.where((student) {
      final matchesSearch =
          query.isEmpty ||
          student.universityId.toLowerCase().contains(query) ||
          student.fullName.toLowerCase().contains(query);

      final matchesStatus =
          _selectedStatus == null || student.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    emit(StudentsLoaded(filteredStudents));
  }

  String _getErrorMessage(Object error) {
    if (error is DioException) {
      if (error.response?.statusCode == 401) {
        return 'Your session has expired. Please sign in again.';
      }

      final data = error.response?.data;

      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }

      return 'Unable to load students. Please try again.';
    }

    return 'Something went wrong. Please try again.';
  }
}
