
import 'package:flutter/material.dart';
import '../../data/models/application_model.dart';

class SubmittedPreferencesCard extends StatelessWidget {
  final List<SubmittedPreference> preferences;

  const SubmittedPreferencesCard({
    super.key,
    required this.preferences,
  });

  @override
  Widget build(BuildContext context) {
    final sortedPreferences = [...preferences]
      ..sort(
        (a, b) => (a.priority ?? 999).compareTo(b.priority ?? 999),
      );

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
          for (int i = 0; i < sortedPreferences.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 25,
                    height: 25,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5D9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${sortedPreferences[i].priority ?? i + 1}',
                      style: const TextStyle(
                        color: Color(0xFF765C24),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      sortedPreferences[i].departmentName,
                      style: const TextStyle(
                        color: Color(0xFF26344A),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i != sortedPreferences.length - 1)
              const Divider(height: 1, color: Color(0xFFECECEC)),
          ],
          if (sortedPreferences.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No preferences available'),
            ),
        ],
      ),
    );
  }
}
