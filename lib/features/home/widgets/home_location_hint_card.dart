import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/home_typography.dart';

class HomeLocationHintCard extends StatelessWidget {
  const HomeLocationHintCard({
    super.key,
    required this.locationLabel,
    this.onCheckTap,
  });

  final String locationLabel;
  final VoidCallback? onCheckTap;

  bool get _isGranted => locationLabel == 'Aktif';

  @override
  Widget build(BuildContext context) {
    final granted = _isGranted;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: granted ? HomePalette.softMint : HomePalette.softBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
        ),
        boxShadow: HomeElevation.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            granted ? Icons.location_on_rounded : Icons.location_off_outlined,
            color: granted ? const Color(0xFF14B8A6) : const Color(0xFF3B82F6),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  granted ? 'Konum izni açık' : 'Konum durumu: $locationLabel',
                  style: HomeTypography.tileTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  granted
                      ? 'SOS ve harita özellikleri konumunla daha doğru çalışır.'
                      : 'Konum izni kapalıysa SOS ve harita özellikleri sınırlı çalışabilir.',
                  style: HomeTypography.tileSubtitle,
                ),
              ],
            ),
          ),
          if (!granted && onCheckTap != null)
            TextButton(
              onPressed: onCheckTap,
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text(
                'Kontrol et',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
