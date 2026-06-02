import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/home_typography.dart';

class SafetyStatusCard extends StatelessWidget {
  const SafetyStatusCard({
    super.key,
    required this.emailVerified,
    required this.hasEmergencyContact,
    required this.locationLabel,
    required this.profilePercent,
    required this.sosReady,
  });

  final bool emailVerified;
  final bool hasEmergencyContact;
  final String locationLabel;
  final int profilePercent;
  final bool sosReady;

  bool get hasMissing =>
      !emailVerified ||
      !hasEmergencyContact ||
      locationLabel != 'Aktif' ||
      profilePercent < 85 ||
      !sosReady;

  String get _locationStatus {
    if (locationLabel == 'Aktif') return 'Açık';
    if (locationLabel == 'Kapalı') return 'Kapalı';
    return 'Bilinmiyor';
  }

  bool get _locationOk => locationLabel == 'Aktif';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: YanYanaColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: YanYanaColors.border),
        boxShadow: HomeElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                sosReady && !hasMissing
                    ? Icons.verified_user_rounded
                    : Icons.health_and_safety_rounded,
                color: sosReady && !hasMissing
                    ? YanYanaColors.secondary
                    : HomePalette.primary,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Güvenlik Durumu',
                  style: HomeTypography.cardTitle,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sosReady
                      ? YanYanaColors.secondary.withValues(alpha: 0.15)
                      : HomePalette.softPink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  sosReady ? 'Hazırsın' : 'Eksik var',
                  style: HomeTypography.caption.copyWith(
                    fontWeight: FontWeight.w800,
                    color: sosReady
                        ? YanYanaColors.secondary
                        : HomePalette.softCoral,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SafetyStatusRow(dir
            label: 'E-posta doğrulama',
            value: emailVerified ? 'Tamam' : 'Eksik',
            ok: emailVerified,
          ),
          _SafetyStatusRow(
            label: 'Acil kişi',
            value: hasEmergencyContact ? 'Tamam' : 'Eksik',
            ok: hasEmergencyContact,
          ),
          _SafetyStatusRow(
            label: 'Konum izni',
            value: _locationStatus,
            ok: _locationOk,
          ),
          _SafetyStatusRow(
            label: 'Profil',
            value: profilePercent >= 85 ? 'Tamam' : '%$profilePercent',
            ok: profilePercent >= 85,
          ),
          _SafetyStatusRow(
            label: 'SOS hazır',
            value: sosReady ? 'Evet' : 'Hayır',
            ok: sosReady,
          ),
        ],
      ),
    );
  }
}

class _SafetyStatusRow extends StatelessWidget {
  const _SafetyStatusRow({
    required this.label,
    required this.value,
    required this.ok,
  });

  final String label;
  final String value;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.info_rounded,
            size: 18,
            color: ok ? YanYanaColors.secondary : HomePalette.textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: HomeTypography.caption),
          ),
          Text(
            value,
            style: HomeTypography.caption.copyWith(
              fontWeight: FontWeight.w800,
              color: ok ? HomePalette.textDark : HomePalette.softCoral,
            ),
          ),
        ],
      ),
    );
  }
}
