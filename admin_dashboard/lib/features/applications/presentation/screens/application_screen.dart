import 'package:admin_dashboard/core/theme/app_colors.dart';
import 'package:admin_dashboard/features/applications/data/models/application_model.dart';
import 'package:admin_dashboard/features/applications/presentation/cubit/application_cubit.dart';
import 'package:admin_dashboard/features/applications/presentation/cubit/application_state.dart';
import 'package:admin_dashboard/features/applications/presentation/widgets/applications_filter_bar.dart';
import 'package:admin_dashboard/features/applications/presentation/widgets/applications_pagination.dart';
import 'package:admin_dashboard/features/applications/presentation/widgets/applications_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedStatus = 'All statuses';

  int _currentPage = 0;

  static const int _rowsPerPage = 5;

  List<ApplicationModel> _getFilteredApplications(
    List<ApplicationModel> applications,
  ) {
    final query = _searchController.text.trim().toLowerCase();

    return applications.where((application) {
      final matchesSearch =
          application.fullName.toLowerCase().contains(query) ||
          application.universityId.toLowerCase().contains(query);

      final matchesStatus =
          _selectedStatus == 'All statuses' ||
          application.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Widget _buildApplicationsContent(List<ApplicationModel> applications) {
    final filteredApplications = _getFilteredApplications(applications);

    final totalPages = (filteredApplications.length / _rowsPerPage).ceil();

    if (totalPages > 0 && _currentPage >= totalPages) {
      _currentPage = totalPages - 1;
    }

    final startIndex = _currentPage * _rowsPerPage;

    final endIndex = (startIndex + _rowsPerPage).clamp(
      0,
      filteredApplications.length,
    );

    final paginatedApplications = filteredApplications.sublist(
      startIndex,
      endIndex,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ApplicationsFilterBar(
              searchController: _searchController,
              selectedStatus: _selectedStatus,
              onSearchChanged: (_) {
                setState(() {
                  _currentPage = 0;
                });
              },
              onStatusChanged: (value) {
                setState(() {
                  _selectedStatus = value;
                  _currentPage = 0;
                });
              },
            ),
            const Divider(height: 1, color: AppColors.border),
            ApplicationsTable(applications: paginatedApplications),
            ApplicationsPagination(
              currentPage: _currentPage,
              totalItems: filteredApplications.length,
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
      context.read<ApplicationCubit>().getApplications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApplicationCubit, ApplicationState>(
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
                  'Applications',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review student applications and submitted preferences.',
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

  Widget _buildContent(ApplicationState state) {
    if (state is ApplicationLoading || state is ApplicationInitial) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state is ApplicationFailure) {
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
                  context.read<ApplicationCubit>().getApplications();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is ApplicationLoaded) {
      return _buildApplicationsContent(state.applications);
    }

    return const SizedBox.shrink();
  }
}
