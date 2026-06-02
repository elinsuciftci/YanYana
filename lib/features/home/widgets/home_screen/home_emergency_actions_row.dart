import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';

class HomeEmergencyActionsRow extends StatelessWidget {
  const HomeEmergencyActionsRow({
    super.key,
    required this.sosBusy,
    required this.onSos,
    required this.onSafeCall,
  });

  final bool sosBusy;
  final VoidCallback onSos;
  final VoidCallback onSafeCall;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 11,
          child: Material(
            color: const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(14),
            elevation: 0,
            shadowColor: HomePaletteShadow.sos,
            child: InkWell(
              onTap: sosBusy ? null : onSos,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: HomeElevation.tile,
                ),
                child: sosBusy
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'SOS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 1.2,
                        ),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 13,
          child: Material(
            color: const Color(0xFF8B5CF6),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onSafeCall,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: HomeElevation.tile,
                ),
                child: const Text(
                  'Güvenli Arama',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Gölge rengi sabiti — home_emergency_actions_row içi.
class HomePaletteShadow {
  HomePaletteShadow._();
  static const sos = Color(0x40EF4444);
}
