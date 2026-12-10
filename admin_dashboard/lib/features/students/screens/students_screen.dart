import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/students_cubit.dart';
import '../cubit/students_state.dart';
import '../models/student_model.dart';

class StudentsScreen extends StatefulWidget {
  final StudentsCubit cubit;

  const StudentsScreen({super.key, required this.cubit});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String? _selectedStatus;
  int _currentPage = 0;

  static const int _rowsPerPage = 10;
  static const double _minimumTableWidth = 900;

  final List<String> _statuses = ['Not Started', 'Confirmed'];

  @override
  void initState() {
    super.initState();
    widget.cubit.getStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchStudents() {
    setState(() {
      _currentPage = 0;
    });

    widget.cubit.searchStudents(_searchController.text);
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _currentPage = 0;
    });

    widget.cubit.searchStudents('');
  }

  void _filterStudents(String? status) {
    setState(() {
      _selectedStatus = status;
      _currentPage = 0;
    });

    widget.cubit.filterStudents(status);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.cubit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Students',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'View and manage student records.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),

              // Search and Filter
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 320,
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: (_) => _searchStudents(),
                      onChanged: (_) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        hintText: 'Search by name or university ID',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.primary,
                        ),
                        suffixIcon: _searchController.text.isEmpty
                            ? IconButton(
                                tooltip: 'Search',
                                icon: const Icon(
                                  Icons.arrow_forward,
                                  color: AppColors.primary,
                                ),
                                onPressed: _searchStudents,
                              )
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(
                                  Icons.close,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: _clearSearch,
                              ),
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String?>(
                      value: _selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Filter by status',
                        labelStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All statuses'),
                        ),
                        ..._statuses.map(
                          (status) => DropdownMenuItem<String?>(
                            value: status,
                            child: Text(status),
                          ),
                        ),
                      ],
                      onChanged: _filterStudents,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Students Content
              Expanded(
                child: BlocBuilder<StudentsCubit, StudentsState>(
                  builder: (context, state) {
                    if (state is StudentsInitial || state is StudentsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }

                    if (state is StudentsLocked) {
                      return _buildMessage(
                        icon: Icons.lock_outline,
                        title: 'Students Data Locked',
                        message: state.message,
                      );
                    }

                    if (state is StudentsFailure) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: AppColors.error,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              state.message,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: widget.cubit.getStudents,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.white,
                              ),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is StudentsLoaded) {
                      if (state.students.isEmpty) {
                        return _buildMessage(
                          icon: Icons.people_outline,
                          title: 'No Students Found',
                          message: 'Try changing your search or filter.',
                        );
                      }

                      return _buildStudentsTable(state.students);
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Empty / Locked Message
  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // Students Table
  Widget _buildStudentsTable(List<StudentModel> students) {
    final totalPages = (students.length / _rowsPerPage).ceil();

    final pageIndex = _currentPage.clamp(0, totalPages - 1);
    final startIndex = pageIndex * _rowsPerPage;

    final endIndex = math.min(startIndex + _rowsPerPage, students.length);

    final pageStudents = students.sublist(startIndex, endIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${students.length} students found',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),

        // Table takes all available width and height.
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tableWidth = math.max(
                constraints.maxWidth,
                _minimumTableWidth,
              );

              const headerHeight = 56.0;

              final availableRowHeight =
                  (constraints.maxHeight - headerHeight) / pageStudents.length;

              final rowHeight = math.max(56.0, availableRowHeight);

              return Card(
                margin: EdgeInsets.zero,
                color: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    height: constraints.maxHeight,
                    child: Column(
                      children: [
                        _buildTableHeader(),
                        Expanded(
                          child: ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: pageStudents.length,

                            separatorBuilder: (context, index) {
                              return const Divider(
                                height: 1,
                                thickness: 0.7,
                                color: AppColors.border,
                              );
                            },
                            itemBuilder: (context, index) {
                              return _buildStudentRow(pageStudents[index]);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Pagination
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Page ${pageIndex + 1} of $totalPages',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              tooltip: 'Previous page',
              onPressed: pageIndex > 0
                  ? () {
                      setState(() {
                        _currentPage = pageIndex - 1;
                      });
                    }
                  : null,
              style: IconButton.styleFrom(
                foregroundColor: AppColors.primary,
                disabledForegroundColor: AppColors.textSecondary,
              ),
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: 'Next page',
              onPressed: pageIndex < totalPages - 1
                  ? () {
                      setState(() {
                        _currentPage = pageIndex + 1;
                      });
                    }
                  : null,
              style: IconButton.styleFrom(
                foregroundColor: AppColors.primary,
                disabledForegroundColor: AppColors.textSecondary,
              ),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ],
    );
  }

  // Table Header
  Widget _buildTableHeader() {
    return Container(
      height: 56,
      color: AppColors.lightBlue,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildHeaderCell('Student Name', flex: 5),
          _buildHeaderCell('University ID', flex: 3),
          _buildHeaderCell('Cumulative GPA', flex: 2),
          _buildHeaderCell('Status', flex: 2),
          _buildHeaderCell('Program', flex: 4),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String title, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStudentRow(StudentModel student) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                student.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                student.universityId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                student.cumulativeGpa.toStringAsFixed(2),
                maxLines: 1,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _buildStatusChip(student.status),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                student.program,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Student Status
  Widget _buildStatusChip(String status) {
    final bool isConfirmed = status == 'Confirmed';

    final Color color = isConfirmed ? AppColors.success : AppColors.warning;

    final Color backgroundColor = isConfirmed
        ? AppColors.lightGreen
        : AppColors.lightYellow;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
