import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
import 'package:yanyana_p/features/home/widgets/scale_tap_wrapper.dart';

/// Erişilebilirlik sekmesine kısayol — mevcut [AccessibilityPage] akışına bağlanır.
class AccessibilityShortcutCard extends StatelessWidget {
  const AccessibilityShortcutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTapWrapper(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: YanYanaColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: YanYanaColors.border),
          boxShadow: HomeElevation.card,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: HomePalette.lavender,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: HomePalette.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Görünümü bana göre ayarla',
                    style: HomeTypography.tileTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Büyük yazı, yüksek kontrast, sesli yönlendirme ve basitleştirilmiş görünüm seçenekleri.',
                    style: HomeTypography.tileSubtitle,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: HomePalette.primary,
            ),
          ],
        ),
      ),
    );
  }
}
