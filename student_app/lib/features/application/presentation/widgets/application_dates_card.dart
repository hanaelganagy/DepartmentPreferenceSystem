
import 'package:flutter/material.dart';

class ApplicationDatesCard extends StatelessWidget {
  final DateTime? submittedAt;
  final DateTime? updateDeadline;
  final DateTime? registrationClosesAt;

  const ApplicationDatesCard({
    super.key,
    this.submittedAt,
    this.updateDeadline,
    this.registrationClosesAt,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'Not available';

    final day = date.day.toString().padLeft(2, '0');
    final month = _monthName(date.month);
    final year = date.year;

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$month $day, $year · $hour:$minute $period';
  }

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];

    return months[month - 1];
  }

  Widget _dateRow(String label, DateTime? date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF929292),
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              _formatDate(date),
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Color(0xFF26344A),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE6E8EC)),
      ),
      child: Column(
        children: [
          _dateRow('Submitted', submittedAt),
          const Divider(height: 1, color: Color(0xFFECECEC)),
          _dateRow('Update deadline', updateDeadline),
          const Divider(height: 1, color: Color(0xFFECECEC)),
          _dateRow('Registration closes', registrationClosesAt),
        ],
      ),
    );
  }
}
