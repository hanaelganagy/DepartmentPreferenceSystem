import 'dart:async';

import 'package:flutter/material.dart';
import 'package:student_app/core/theme/app_colors.dart';

import '../models/registration_status_model.dart';

class RegistrationCard extends StatefulWidget {
  final RegistrationStatusModel registrationStatus;
  final VoidCallback? onBrowseDepartments;

  const RegistrationCard({
    super.key,
    required this.registrationStatus,
    this.onBrowseDepartments,
  });

  @override
  State<RegistrationCard> createState() => _RegistrationCardState();
}

class _RegistrationCardState extends State<RegistrationCard> {
  Timer? _timer;

  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();

    _updateCountdown();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;

      setState(() {
        _updateCountdown();
      });
    });
  }

  @override
  void didUpdateWidget(covariant RegistrationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateCountdown();
  }

  void _updateCountdown() {
    final status = widget.registrationStatus;
    final closesAt = status.closesAt;

    if (!status.isOpen || closesAt == null) {
      _remainingTime = Duration.zero;
      return;
    }

    final difference = closesAt.difference(DateTime.now());

    _remainingTime = difference.isNegative ? Duration.zero : difference;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final localDate = date.toLocal();

    return '${months[localDate.month - 1]} '
        '${localDate.day}, ${localDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.registrationStatus;

    final isOpen =
        status.isOpen &&
        (status.closesAt == null || _remainingTime > Duration.zero);

    final days = _remainingTime.inDays;

    final hours = _remainingTime.inHours % 24;

    final minutes = _remainingTime.inMinutes % 60;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Registration Status
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),

                decoration: BoxDecoration(
                  color: const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,

                      decoration: BoxDecoration(
                        color: isOpen
                            ? const Color(0xFF8DE2AF)
                            : AppColors.pink,

                        shape: BoxShape.circle,
                      ),
                    ),

                    const SizedBox(width: 7),

                    Text(
                      isOpen
                          ? 'Registration is open'
                          : 'Registration is closed',

                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              const Icon(
                Icons.calendar_month_outlined,
                color: Colors.white,
                size: 26,
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Title
          Text(
            isOpen ? 'Submit before the deadline' : 'Registration is closed',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          // Registration Deadline
          Text(
            isOpen && status.closesAt != null
                ? 'Registration closes '
                      '${_formatDate(status.closesAt!)}'
                : isOpen
                ? status.message
                : 'The registration period is closed.',

            style: const TextStyle(color: Color(0xFFDFE7FF), fontSize: 12),
          ),

          // Countdown
          if (isOpen && status.closesAt != null) ...[
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(child: _buildTimeBox(days, 'Days')),

                const SizedBox(width: 10),

                Expanded(child: _buildTimeBox(hours, 'Hours')),

                const SizedBox(width: 10),

                Expanded(child: _buildTimeBox(minutes, 'Minutes')),
              ],
            ),
          ],

          const SizedBox(height: 20),

          // Browse Departments Button
          SizedBox(
            width: double.infinity,
            height: 48,

            child: ElevatedButton(
              onPressed: isOpen ? widget.onBrowseDepartments : null,

              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: const Color(0xFF20365D),

                disabledBackgroundColor: const Color(0xFF8995AA),

                disabledForegroundColor: Colors.white,

                elevation: 0,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  Text(
                    'Browse departments',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                  SizedBox(width: 10),

                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeBox(int value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),

      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          Text(
            value.toString().padLeft(2, '0'),

            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,

            style: const TextStyle(color: Color(0xFFDFE7FF), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
