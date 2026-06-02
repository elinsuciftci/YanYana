import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_palette.dart';

class DashboardErrorCard extends StatelessWidget {
  const DashboardErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HomePalette.softPink,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HomePalette.softCoral.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bazı veriler yüklenemedi',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: HomePalette.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message.isNotEmpty
                ? message
                : 'İnternet bağlantını kontrol edip tekrar deneyebilirsin.',
            style: const TextStyle(
              fontSize: 13,
              color: HomePalette.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onRetry,
            child: const Text('Tekrar dene'),
          ),
        ],
      ),
    );
  }
}
