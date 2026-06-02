import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';

/// Kısa fayda satırları — giriş/kayıt üst alanı.
class AuthIntroBenefits extends StatelessWidget {
  const AuthIntroBenefits({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: const [
        _BenefitRow(
          icon: Icons.emergency_share_rounded,
          color: YanYanaColors.sos,
          background: Color(0xFFFFF0F3),
          text: 'Acil durumda güvenilir kişine ulaş',
        ),
        SizedBox(height: 8),
        _BenefitRow(
          icon: Icons.map_outlined,
          color: YanYanaColors.primary,
          background: Color(0xFFF3EEFF),
          text: 'Erişilebilir mekanları keşfet',
        ),
        SizedBox(height: 8),
        _BenefitRow(
          icon: Icons.groups_rounded,
          color: YanYanaColors.secondary,
          background: Color(0xFFE8F8F0),
          text: 'Topluluk ve gönüllülerle destek al',
        ),
      ],
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: YanYanaColors.textDark,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
