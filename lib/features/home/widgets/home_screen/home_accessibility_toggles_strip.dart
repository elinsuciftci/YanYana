import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/accessibility_service.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_typography.dart';

class HomeAccessibilityTogglesStrip extends StatelessWidget {
  const HomeAccessibilityTogglesStrip({
    super.key,
    required this.voiceReadingOn,
    required this.liveCaptionOn,
    required this.onVoiceReadingChanged,
    required this.onLiveCaptionChanged,
    required this.onOpenAccessibilityTab,
  });

  final bool voiceReadingOn;
  final bool liveCaptionOn;
  final ValueChanged<bool> onVoiceReadingChanged;
  final ValueChanged<bool> onLiveCaptionChanged;
  final VoidCallback onOpenAccessibilityTab;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _ToggleChip(
            label: 'Sesli Okuma Modu',
            icon: Icons.record_voice_over_rounded,
            active: voiceReadingOn,
            onChanged: (v) async {
              onVoiceReadingChanged(v);
              if (v) {
                await AccessibilityService.instance.speak(
                  'Sesli okuma modu açıldı. Ana sayfa içeriği okunabilir.',
                );
              } else {
                await AccessibilityService.instance.stop();
              }
            },
          ),
          const SizedBox(width: 10),
          _ToggleChip(
            label: 'Canlı Altyazı',
            icon: Icons.closed_caption_rounded,
            active: liveCaptionOn,
            onChanged: (v) {
              onLiveCaptionChanged(v);
              if (v) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Canlı altyazı simülasyonu etkin.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
          const SizedBox(width: 10),
          ActionChip(
            avatar: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Erişim ayarları'),
            onPressed: onOpenAccessibilityTab,
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final bool active;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEEF2FF) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
        ),
        boxShadow: HomeElevation.tile,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF6366F1)),
          const SizedBox(width: 8),
          Text(label, style: HomeTypography.caption),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: active,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF6366F1),
          ),
        ],
      ),
    );
  }
}
