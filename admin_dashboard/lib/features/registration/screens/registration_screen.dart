import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/registration_cubit.dart';
import '../cubit/registration_state.dart';
import '../models/registration_model.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  // Format Date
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

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day} ${months[date.month - 1]} '
        '${date.year} - $hour:$minute';
  }

  // Close Registration Confirmation
  Future<void> _confirmClose(BuildContext context) async {
    final cubit = context.read<RegistrationCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Close Registration?'),
          content: const Text(
            'Students will no longer be able to submit or '
            'update their preferences. Registration data '
            'will be locked.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Close & Lock'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await cubit.closeRegistration();
    }
  }

  // Reopen / New Batch Dialog
  Future<void> _showDaysDialog(
    BuildContext context, {
    required bool isNewBatch,
  }) async {
    final cubit = context.read<RegistrationCubit>();

    final days = await showDialog<int>(
      context: context,
      builder: (_) => _RegistrationDaysDialog(isNewBatch: isNewBatch),
    );

    if (days == null || !context.mounted) return;

    if (isNewBatch) {
      await cubit.createNewBatch(days);
    } else {
      await cubit.reopenRegistration(days);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegistrationCubit, RegistrationState>(
      listener: (context, state) {
        if (state is RegistrationLoaded && state.message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message!),
                backgroundColor: AppColors.success,
              ),
            );
        }

        if (state is RegistrationFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
        }
      },
      builder: (context, state) {
        if (state is RegistrationInitial || state is RegistrationLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        RegistrationModel? registration;

        if (state is RegistrationLoaded) {
          registration = state.registration;
        } else if (state is RegistrationActionLoading) {
          registration = state.registration;
        } else if (state is RegistrationFailure) {
          registration = state.registration;
        }

        if (registration == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.error,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    state is RegistrationFailure
                        ? state.message
                        : 'Unable to load registration.',
                    textAlign: TextAlign.center,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    context.read<RegistrationCubit>().getStatus();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final isLoading = state is RegistrationActionLoading;

        final canPerformAction = state is RegistrationLoaded;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Heading
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Registration Period',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Manage registration periods and batches.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    onPressed: isLoading
                        ? null
                        : () {
                            context.read<RegistrationCubit>().getStatus();
                          },
                    icon: const Icon(Icons.refresh, color: AppColors.primary),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              if (isLoading) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 16),
              ],

              if (state is RegistrationFailure) ...[
                Text(
                  'Refresh the registration status before '
                  'performing another action.',
                  style: const TextStyle(color: AppColors.error),
                ),
                const SizedBox(height: 16),
              ],

              // Current Registration
              _buildStatusCard(registration),

              const SizedBox(height: 32),

              const Text(
                'Registration Controls',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 16),

              // Close Registration
              _buildActionCard(
                icon: Icons.lock_outline,
                title: 'Close Registration',
                description: 'Stop submissions and lock registration data.',
                buttonText: 'Close & Lock',
                color: AppColors.error,
                iconBackground: AppColors.lightRed,
                onPressed: canPerformAction && registration.isOpen
                    ? () => _confirmClose(context)
                    : null,
              ),

              const SizedBox(height: 16),

              // Reopen Registration
              _buildActionCard(
                icon: Icons.lock_open_outlined,
                title: 'Reopen Registration',
                description: 'Allow students to submit or update preferences.',
                buttonText: 'Reopen',
                color: AppColors.primary,
                iconBackground: AppColors.lightBlue,
                onPressed:
                    canPerformAction &&
                        registration.isActive &&
                        registration.isClosed
                    ? () => _showDaysDialog(context, isNewBatch: false)
                    : null,
              ),

              const SizedBox(height: 16),

              // New Batch
              _buildActionCard(
                icon: Icons.add_circle_outline,
                title: 'Create New Batch',
                description: 'Start a new registration cycle.',
                buttonText: 'New Batch',
                color: AppColors.primary,
                iconBackground: AppColors.lightBlue,
                onPressed: canPerformAction
                    ? () => _showDaysDialog(context, isNewBatch: true)
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  // Current Registration Card
  Widget _buildStatusCard(RegistrationModel registration) {
    final isOpen = registration.isOpen;

    final status = !registration.isActive
        ? 'Inactive'
        : isOpen
        ? 'Open'
        : 'Closed';

    final statusColor = !registration.isActive
        ? AppColors.textSecondary
        : isOpen
        ? AppColors.success
        : AppColors.error;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Batch',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      registration.batchName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final opening = _buildDateItem(
                'Opening Date',
                _formatDate(registration.opensAt),
              );

              final closing = _buildDateItem(
                'Closing Date',
                _formatDate(registration.closesAt),
              );

              if (constraints.maxWidth < 500) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [opening, const SizedBox(height: 20), closing],
                );
              }

              return Row(
                children: [
                  Expanded(child: opening),
                  Expanded(child: closing),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  // Reusable Action Card
  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String description,
    required String buttonText,
    required Color color,
    required Color iconBackground,
    required VoidCallback? onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final information = Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final button = ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: color),
            onPressed: onPressed,
            child: Text(buttonText),
          );

          if (constraints.maxWidth < 500) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                information,
                const SizedBox(height: 16),
                SizedBox(width: double.infinity, child: button),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: information),
              const SizedBox(width: 24),
              button,
            ],
          );
        },
      ),
    );
  }
}

// Reopen & New Batch Dialog
class _RegistrationDaysDialog extends StatefulWidget {
  final bool isNewBatch;

  const _RegistrationDaysDialog({required this.isNewBatch});

  @override
  State<_RegistrationDaysDialog> createState() =>
      _RegistrationDaysDialogState();
}

class _RegistrationDaysDialogState extends State<_RegistrationDaysDialog> {
  final _formKey = GlobalKey<FormState>();
  final _daysController = TextEditingController();

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.isNewBatch ? 'Create New Batch' : 'Reopen Registration',
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isNewBatch
                    ? 'Creating a new batch starts a new '
                          'registration cycle and may affect '
                          'existing registration data.'
                    : 'Enter the number of days to reopen '
                          'the registration period.',
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: widget.isNewBatch
                      ? 'Batch duration (days)'
                      : 'Additional days',
                  hintText: 'Enter number of days',
                ),
                validator: (value) {
                  final days = int.tryParse(value ?? '');

                  if (days == null || days <= 0) {
                    return 'Enter a valid number of days';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, int.parse(_daysController.text));
            }
          },
          child: Text(widget.isNewBatch ? 'Create Batch' : 'Reopen'),
        ),
      ],
    );
  }
}
