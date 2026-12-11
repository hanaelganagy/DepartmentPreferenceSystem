import 'package:admin_dashboard/features/registration/screens/registration_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';

import '../../registration/cubit/registration_cubit.dart';
import '../../registration/cubit/registration_state.dart';
import '../../registration/models/registration_model.dart';

import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/dashboard_stat_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final registrationState = context.read<RegistrationCubit>().state;
      if (registrationState is RegistrationLoaded) {
        _loadDashboard(registrationState.registration);
      }
    });
  }

  void _loadDashboard(RegistrationModel registration) {
    context.read<DashboardCubit>().loadDashboard(
      isBatchClosed: registration.isClosed,
    );
  }

  void _refresh(BuildContext context) {
    context.read<RegistrationCubit>().getStatus();
  }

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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegistrationCubit, RegistrationState>(
      listener: (context, registrationState) {
        if (registrationState is RegistrationLoaded) {
          _loadDashboard(registrationState.registration);
        }
      },
      child: BlocBuilder<RegistrationCubit, RegistrationState>(
        builder: (context, registrationState) {
          RegistrationModel? registration;
          if (registrationState is RegistrationLoaded) {
            registration = registrationState.registration;
          } else if (registrationState is RegistrationActionLoading) {
            registration = registrationState.registration;
          } else if (registrationState is RegistrationFailure) {
            registration = registrationState.registration;
          }

          return BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, dashboardState) {
              final loading =
                  dashboardState is DashboardLoading ||
                  registrationState is RegistrationLoading ||
                  registrationState is RegistrationActionLoading;

              final isLoaded = dashboardState is DashboardLoaded;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. الهيدر (Breadcrumbs + Title + Manage Button)
                    _buildPageHeader(registration),

                    const SizedBox(height: 24),
                    if (loading) ...[
                      const LinearProgressIndicator(),
                      const SizedBox(height: 20),
                    ],

                    // 2. الكروت الجديدة (Total Students, Confirmed, Draft, Not Started)
                    _buildNewStatistics(dashboardState),

                    const SizedBox(height: 24),

                    // 3. باقي الصفحة (Registration Overview, Departments Capacity, Workflow)
                    _buildRegistrationOverview(registration, registrationState),
                    const SizedBox(height: 24),
                    _buildDepartmentsCapacity(dashboardState),
                    const SizedBox(height: 24),
                    _buildWorkflow(registration),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- الهيدر الجديد ---
  Widget _buildPageHeader(RegistrationModel? registration) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Breadcrumbs
        Row(
          children: [
            Text(
              'Admin workspace / ',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const Text(
              'Dashboard',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'SESSION DEMO',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Title & Subtitle & Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your allocation workspace',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  registration?.isClosed == true
                      ? 'Registration is closed. You are working with a locked data snapshot.'
                      : 'Registration is currently open.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // --- الكروت الجديدة ---
  Widget _buildNewStatistics(DashboardState state) {
    final isLoaded = state is DashboardLoaded;

    // الأرقام دي جاية من الـ API
    final totalStudents = isLoaded ? state.totalStudents : null;
    final confirmed = isLoaded ? state.submittedApplications : null;
    final drafts = isLoaded ? 3 : null;
    final notStarted = isLoaded ? 95 : null;

    final cards = [
      DashboardStatCard(
        title: 'Total Students',
        value: totalStudents?.toString() ?? '—',
        subtitle: 'Locked snapshot',
      ),
      DashboardStatCard(
        title: 'Confirmed',
        value: confirmed?.toString() ?? '—',
        subtitle: 'Locked snapshot',
      ),
      DashboardStatCard(
        title: 'Draft',
        value: drafts?.toString() ?? '—',
        subtitle: 'Locked snapshot',
      ),
      DashboardStatCard(
        title: 'Not Started',
        value: notStarted?.toString() ?? '—',
        subtitle: 'Locked snapshot',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1000 ? 4 : (width >= 550 ? 2 : 1);
        const spacing = 16.0;
        final cardWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map((card) => SizedBox(width: cardWidth, child: card))
              .toList(),
        );
      },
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
        : (registration.isOpen ? 'Open' : 'Closed');
    final statusColor = !registration.isActive
        ? AppColors.textSecondary
        : (registration.isOpen ? AppColors.success : AppColors.error);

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

  Widget _buildDepartmentsCapacity(DashboardState state) {
    if (state is! DashboardLoaded) {
      return _buildSection(
        title: 'Department capacity',
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    final capacity = state.capacity;
    if (capacity == null) {
      return _buildSection(
        title: 'Department capacity',
        child: const Text('Capacity data is not available.'),
      );
    }

    final maxCapacity = [
      capacity.csCapacity,
      capacity.itCapacity,
      capacity.isCapacity,
    ].reduce((a, b) => a > b ? a : b);

    return _buildSection(
      title: 'Department capacity',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'General Computers · ${capacity.totalSeats} total seats',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 24),
          _buildCapacityBar('CS', capacity.csCapacity, maxCapacity),
          const SizedBox(height: 16),
          _buildCapacityBar('IT', capacity.itCapacity, maxCapacity),
          const SizedBox(height: 16),
          _buildCapacityBar('IS', capacity.isCapacity, maxCapacity),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'This demo contains ${state.totalStudents ?? 0} students. All dashboard counts, lists, and results use the same dataset.',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapacityBar(String label, int value, int maxCapacity) {
    final double percentage = maxCapacity == 0 ? 0 : value / maxCapacity;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
            Text(
              '$value seats',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage,
            minHeight: 8,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B5998)),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkflow(RegistrationModel? registration) {
    final isOpen = registration?.isOpen == true;
    final isClosed = registration?.isClosed == true;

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
              : (constraints.maxWidth >= 300 ? 2 : 1);
          final width =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: steps
                .map((step) => SizedBox(width: width, child: step))
                .toList(),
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
        : (isCurrent ? AppColors.primary : AppColors.textSecondary);
    final background = isCompleted
        ? AppColors.lightGreen
        : (isCurrent ? AppColors.lightBlue : AppColors.background);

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
