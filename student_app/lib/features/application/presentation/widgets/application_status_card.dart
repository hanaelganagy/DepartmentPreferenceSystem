import 'package:flutter/material.dart';

class ApplicationStatusCard extends StatelessWidget {
  final Duration remainingTime;
  final bool isUpdateWindowOpen;

  const ApplicationStatusCard({
    super.key,
    required this.remainingTime,
    required this.isUpdateWindowOpen,
  });

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes =
        (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds =
        (duration.inSeconds % 60).toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final time = remainingTime.isNegative
        ? Duration.zero
        : remainingTime;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF354F91),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.circle,
                size: 8,
                color: isUpdateWindowOpen
                    ? const Color(0xFF80D6A5)
                    : Colors.redAccent,
              ),
              const SizedBox(width: 5),
              Text(
                isUpdateWindowOpen
                    ? 'Update window open'
                    : 'Update window closed',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _formatDuration(time),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            isUpdateWindowOpen
                ? 'until editing is locked'
                : 'Editing is no longer available',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
