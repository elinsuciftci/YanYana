import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_palette.dart';

/// Bas-konuş sırasında tam ekran kayıt göstergesi.
class PttRecordingOverlay extends StatefulWidget {
  const PttRecordingOverlay({super.key});

  @override
  State<PttRecordingOverlay> createState() => _PttRecordingOverlayState();
}

class _PttRecordingOverlayState extends State<PttRecordingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final scale = 1 + _pulse.value * 0.18;
              return Transform.scale(
                scale: scale,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 22,
                  ),
                  decoration: BoxDecoration(
                    color: HomePalette.softCoral.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: HomePalette.softCoral.withValues(alpha: 0.5),
                        blurRadius: 24,
                        spreadRadius: 4 * _pulse.value,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.mic_rounded,
                        color: Colors.white,
                        size: 48 + 8 * _pulse.value,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Ses kaydediliyor',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Canlı yayın · Bırakınca gönderilir',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
