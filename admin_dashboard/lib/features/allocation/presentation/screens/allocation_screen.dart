import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:admin_dashboard/core/theme/app_colors.dart';

import 'package:admin_dashboard/features/allocation/presentation/cubit/allocation_cubit.dart';
import 'package:admin_dashboard/features/allocation/presentation/cubit/allocation_state.dart';

import 'package:admin_dashboard/features/allocation/presentation/widgets/allocation_header.dart';
import 'package:admin_dashboard/features/allocation/presentation/widgets/allocation_stats_cards.dart';
import 'package:admin_dashboard/features/allocation/presentation/widgets/allocation_summary_panel.dart';
import 'package:admin_dashboard/features/allocation/presentation/widgets/allocation_table.dart';
import 'package:admin_dashboard/features/allocation/presentation/widgets/departments_tabs.dart';
import 'package:admin_dashboard/features/allocation/presentation/widgets/publish_allocation_banner.dart';
import 'package:admin_dashboard/features/allocation/presentation/widgets/run_allocation_banner.dart';

class AllocationScreen extends StatefulWidget {
  const AllocationScreen({super.key});

  @override
  State<AllocationScreen> createState() => _AllocationScreenState();
}

class _AllocationScreenState extends State<AllocationScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const int _rowsPerPage = 5;

  int _currentPage = 0;
  int _selectedDepartmentIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AllocationCubit>().getPreview();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

 

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AllocationCubit, AllocationState>(
      listener: (context, state) {
        if (state is AllocationLoaded && state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message!),
              backgroundColor: AppColors.success,
            ),
          );
        }

        if (state is AllocationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return Container(
          color: AppColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AllocationHeader(),
                const SizedBox(height: 28),
                _buildContent(context, state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, AllocationState state) {
    final cubit = context.read<AllocationCubit>();

    final isLoadingPreview =
        state is AllocationLoading &&
        state.operation == AllocationOperation.preview;

    final isRunning =
        state is AllocationLoading &&
        state.operation == AllocationOperation.run;

    if (isLoadingPreview) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state is AllocationFailure &&
        state.operation == AllocationOperation.preview) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.error,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => cubit.getPreview(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildRunBanner(cubit, isRunning),
        ],
      );
    }

    final previewData = cubit.preview;

    if (previewData == null) {
      return _buildRunBanner(cubit, isRunning);
    }

    if (previewData.departments.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'No departments available.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    if (_selectedDepartmentIndex >= previewData.departments.length) {
      _selectedDepartmentIndex = 0;
    }

    final selectedDepartment =
        previewData.departments[_selectedDepartmentIndex];

    final query = _searchController.text.trim().toLowerCase();

    final filteredStudents = selectedDepartment.students.where((student) {
      final matchesSearch =
          student.studentName.toLowerCase().contains(query) ||
          student.universityId.toLowerCase().contains(query);

      return matchesSearch;
    }).toList();

    final totalPages = (filteredStudents.length / _rowsPerPage).ceil();

    if (_currentPage >= totalPages && totalPages > 0) {
      _currentPage = totalPages - 1;
    }

    if (totalPages == 0) {
      _currentPage = 0;
    }

    final startIndex = _currentPage * _rowsPerPage;

    final endIndex = (startIndex + _rowsPerPage).clamp(
      0,
      filteredStudents.length,
    );

    final paginatedStudents = filteredStudents.sublist(startIndex, endIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AllocationStatsCards(
          summary: previewData.summary,
          departments: previewData.departments,
        ),

        const SizedBox(height: 16),

        _buildRunBanner(cubit, isRunning),

        const SizedBox(height: 16),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Column(
                children: [
                  DepartmentsTabBar(
                    departments: previewData.departments,
                    selectedIndex: _selectedDepartmentIndex,
                    onTabChanged: (index) {
                      setState(() {
                        _selectedDepartmentIndex = index;
                        _currentPage = 0;
                        _searchController.clear();
                      });
                    },
                  ),

                  const SizedBox(height: 12),

                  AllocationTable(
                    students: paginatedStudents,
                    searchController: _searchController,
                    onSearchChanged: (_) {
                      setState(() {
                        _currentPage = 0;
                      });
                    },
                    availableSeats: selectedDepartment.capacity,
                    currentPage: _currentPage,
                    totalItems: filteredStudents.length,
                    rowsPerPage: _rowsPerPage,
                    onPageChanged: (page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              flex: 1,
              child: AllocationSummaryPanel(
                summary: previewData.summary,
                departments: previewData.departments,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        PublishResultsBar(
          isPublishing:
              state is AllocationLoading &&
              state.operation == AllocationOperation.publish,
          isPublished: cubit.isPublished,
          canPublish: cubit.hasSuccessfulAllocation,
          onPublish: () async {
            await cubit.publishResults();
          },
        ),
      ],
    );
  }

  Widget _buildRunBanner(AllocationCubit cubit, bool isRunning) {
    return AllocationRunBanner(
      hasRun: cubit.hasSuccessfulAllocation,
      isLoading: isRunning,
      onRun: () async {
        await cubit.runAllocation();

        if (!mounted) return;

        if (cubit.hasSuccessfulAllocation) {
          setState(() {
            _currentPage = 0;
            _selectedDepartmentIndex = 0;
            _searchController.clear();
          });
        }
      },
    );
  }
}
