import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:admin_dashboard/features/allocation/data/models/allocation_model.dart';
import 'package:admin_dashboard/features/results/presentation/cubit/results_cubit.dart';
import 'package:admin_dashboard/features/results/presentation/cubit/results_state.dart';
import 'package:admin_dashboard/features/results/presentation/widgets/results_table.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  final TextEditingController _searchController = TextEditingController();

  int _currentPage = 0;

  static const int _rowsPerPage = 10;

  List<AllocationResultModel> _getFilteredResults(
    List<AllocationResultModel> results,
  ) {
    final query = _searchController.text.trim().toLowerCase();

    return results.where((student) {
      return student.studentName.toLowerCase().contains(query) ||
          student.universityId.toLowerCase().contains(query);
    }).toList();
  }

  Widget _buildResultsContent(List<AllocationResultModel> results) {
    final filteredResults = _getFilteredResults(results);

    final totalPages = (filteredResults.length / _rowsPerPage).ceil();

    if (totalPages == 0) {
      _currentPage = 0;
    } else if (_currentPage >= totalPages) {
      _currentPage = totalPages - 1;
    }

    final startIndex = _currentPage * _rowsPerPage;

    final endIndex = (startIndex + _rowsPerPage).clamp(
      0,
      filteredResults.length,
    );

    final paginatedResults = filteredResults.sublist(startIndex, endIndex);

    return ResultsTable(
      students: paginatedResults,
      searchController: _searchController,
      onSearchChanged: (_) {
        setState(() {
          _currentPage = 0;
        });
      },
      currentPage: _currentPage,
      totalItems: filteredResults.length,
      rowsPerPage: _rowsPerPage,
      onPageChanged: (page) {
        setState(() {
          _currentPage = page;
        });
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResultsCubit>().getResults();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResultsCubit, ResultsState>(
      builder: (context, state) {
        return Container(
          color: AppColors.background,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Heading
                const Text(
                  'Allocation Results',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'View final student department assignments.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 28),

                _buildContent(state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(ResultsState state) {
    if (state is ResultsLoading || state is ResultsInitial) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state is ResultsFailure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 40),
              const SizedBox(height: 12),
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  context.read<ResultsCubit>().getResults();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is ResultsLoaded) {
      return _buildResultsContent(state.response.results);
    }

    return const SizedBox.shrink();
  }
}
