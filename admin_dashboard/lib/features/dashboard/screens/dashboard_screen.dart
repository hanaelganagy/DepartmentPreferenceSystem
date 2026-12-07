import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';

import '../../registration/cubit/registration_cubit.dart';
import '../../registration/cubit/registration_state.dart';
import '../../registration/models/registration_model.dart';

import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../models/department_model.dart';
import '../widgets/dashboard_stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} '
        '${months[date.month - 1]} '
        '${date.year}';
  }

  void _refresh(BuildContext context) {
    context.read<RegistrationCubit>().getStatus();
    context.read<DashboardCubit>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegistrationCubit, RegistrationState>(
      builder: (context, registrationState) {
        RegistrationModel? registration;

        if (registrationState is RegistrationLoaded) {
          registration = registrationState.registration;
        } else if (registrationState is RegistrationActionLoading) {
          registration = registrationState.registration;
        }

        final isLocked = registration?.isOpen == true;

        return BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, dashboardState) {
            final departments = dashboardState is DashboardLoaded
                ? dashboardState.departments
                : <DepartmentModel>[];

            final departmentsLoaded = dashboardState is DashboardLoaded;

            final loading =
                dashboardState is DashboardLoading ||
                registrationState is RegistrationLoading ||
                registrationState is RegistrationActionLoading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dashboard Heading
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dashboard',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Overview of student registration '
                              'and department allocation.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh Dashboard',
                        onPressed: loading ? null : () => _refresh(context),
                        icon: const Icon(
                          Icons.refresh,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  if (loading) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 20),
                  ],

                  // Statistics
                  _buildStatistics(
                    isLocked: isLocked,
                    departmentCount: departmentsLoaded
                        ? departments.length.toString()
                        : '—',
                    departmentsLoaded: departmentsLoaded,
                  ),

                  const SizedBox(height: 24),

                  if (isLocked) ...[
                    _buildLockedNotice(),
                    const SizedBox(height: 24),
                  ],

                  // Registration Overview
                  _buildRegistrationOverview(registration, registrationState),

                  const SizedBox(height: 24),

                  // Departments
                  _buildDepartmentsOverview(departments, dashboardState),

                  const SizedBox(height: 24),

                  // Allocation Workflow
                  _buildWorkflow(registration),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatistics({
    required bool isLocked,
    required String departmentCount,
    required bool departmentsLoaded,
  }) {
    final unavailableMessage = isLocked
        ? 'Available after registration closes'
        : 'Statistics not available yet';

    final cards = [
      DashboardStatCard(
        title: 'Total Students',
        value: '—',
        subtitle: unavailableMessage,
        icon: Icons.people_outline,
        color: AppColors.primary,
        isLocked: isLocked,
      ),
      DashboardStatCard(
        title: 'Total Applications',
        value: '—',
        subtitle: unavailableMessage,
        icon: Icons.description_outlined,
        color: AppColors.info,
        isLocked: isLocked,
      ),
      DashboardStatCard(
        title: 'Submitted Applications',
        value: '—',
        subtitle: unavailableMessage,
        icon: Icons.check_circle_outline,
        color: AppColors.success,
        isLocked: isLocked,
      ),
      DashboardStatCard(
        title: 'Departments',
        value: departmentCount,
        subtitle: departmentsLoaded
            ? 'Available departments'
            : 'Department data unavailable',
        icon: Icons.school_outlined,
        color: AppColors.primary,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 1000
            ? 4
            : width >= 550
            ? 2
            : 1;

        const spacing = 16.0;

        final cardWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards.map((card) {
            return SizedBox(width: cardWidth, child: card);
          }).toList(),
        );
      },
    );
  }

  Widget _buildLockedNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.primary),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Student and application data is locked '
              'while registration is open.',
              style: TextStyle(color: AppColors.primary, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegistrationOverview(
    RegistrationModel? registration,
    RegistrationState state,
  ) {
    if (registration == null) {
      return _buildSection(
        title: 'Registration Overview',
        child: Text(
          state is RegistrationFailure
              ? state.message
              : 'Loading registration status...',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    final status = !registration.isActive
        ? 'Inactive'
        : registration.isOpen
        ? 'Open'
        : 'Closed';

    final statusColor = !registration.isActive
        ? AppColors.textSecondary
        : registration.isOpen
        ? AppColors.success
        : AppColors.error;

    return _buildSection(
      title: 'Registration Overview',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Batch',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            registration.batchName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          Wrap(
            spacing: 60,
            runSpacing: 20,
            children: [
              _buildInfoItem(
                icon: Icons.calendar_today_outlined,
                title: 'Opening Date',
                value: _formatDate(registration.opensAt),
              ),
              _buildInfoItem(
                icon: Icons.event_outlined,
                title: 'Closing Date',
                value: _formatDate(registration.closesAt),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 23),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDepartmentsOverview(
    List<DepartmentModel> departments,
    DashboardState state,
  ) {
    return _buildSection(
      title: 'Departments Overview',
      child: state is DashboardFailure
          ? Text(state.message, style: const TextStyle(color: AppColors.error))
          : state is! DashboardLoaded
          ? const Center(child: CircularProgressIndicator())
          : departments.isEmpty
          ? const Text('No departments found.')
          : Column(
              children: List.generate(departments.length, (index) {
                final department = departments[index];

                return Column(
                  children: [
                    if (index > 0) const Divider(),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.lightBlue,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              department.code,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  department.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  department.collegeName,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.school_outlined,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
    );
  }

  Widget _buildWorkflow(RegistrationModel? registration) {
    final isOpen = registration?.isOpen == true;
    final isClosed =
        registration?.isActive == true && registration?.isClosed == true;

    return _buildSection(
      title: 'Allocation Workflow',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final steps = [
            _buildWorkflowStep(
              number: 1,
              title: 'Registration',
              icon: Icons.edit_note,
              isCurrent: isOpen,
              isCompleted: isClosed,
            ),
            _buildWorkflowStep(
              number: 2,
              title: 'Close & Lock',
              icon: Icons.lock_outline,
              isCompleted: isClosed,
            ),
            _buildWorkflowStep(
              number: 3,
              title: 'Allocation',
              icon: Icons.account_tree_outlined,
            ),
            _buildWorkflowStep(
              number: 4,
              title: 'Publish Results',
              icon: Icons.emoji_events_outlined,
            ),
          ];

          const spacing = 12.0;

          final columns = constraints.maxWidth >= 650
              ? 4
              : constraints.maxWidth >= 300
              ? 2
              : 1;

          final width =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: steps.map((step) {
              return SizedBox(width: width, child: step);
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildWorkflowStep({
    required int number,
    required String title,
    required IconData icon,
    bool isCurrent = false,
    bool isCompleted = false,
  }) {
    final color = isCompleted
        ? AppColors.success
        : isCurrent
        ? AppColors.primary
        : AppColors.textSecondary;

    final background = isCompleted
        ? AppColors.lightGreen
        : isCurrent
        ? AppColors.lightBlue
        : AppColors.background;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(isCompleted ? Icons.check_circle : icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text('Step $number', style: TextStyle(color: color, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),

          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 16),

          child,
        ],
      ),
    );
  }
}
