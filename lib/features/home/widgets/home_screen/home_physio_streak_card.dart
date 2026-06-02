import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_typography.dart';

class HomePhysioStreakCard extends StatelessWidget {
  const HomePhysioStreakCard({
    super.key,
    required this.streakDays,
    required this.completedToday,
    required this.onComplete,
  });

  final int streakDays;
  final bool completedToday;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final subtitle = completedToday
        ? 'Bugün egzersiz tamamlandı'
        : 'Bugün egzersiz tamamlanmadı';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: HomeElevation.card,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: Color(0xFFF97316),
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fizik Tedavi Takibi',
                  style: HomeTypography.sectionTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  '$streakDays Günlük Seri • $subtitle',
                  style: HomeTypography.caption,
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: completedToday ? null : onComplete,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0D9488),
              disabledBackgroundColor: const Color(0xFF94A3B8),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Tamamla'),
          ),
        ],
      ),
    );
  }
}
