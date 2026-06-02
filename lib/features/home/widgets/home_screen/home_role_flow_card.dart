import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

class HomeRoleFlowCard extends StatelessWidget {
  const HomeRoleFlowCard({
    super.key,
    required this.role,
    required this.activeVolunteerCount,
    required this.onOpenMap,
    this.onOpenProfile,
  });

  final UserRole role;
  final int activeVolunteerCount;
  final VoidCallback onOpenMap;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(role);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: switch (role) {
          UserRole.isletme => (onOpenProfile ?? onOpenMap),
          UserRole.normal => (onOpenProfile ?? onOpenMap),
          _ => onOpenMap,
        },
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: style.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: HomeElevation.card,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(style.icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      style.title,
                      style: HomeTypography.greetingTitle.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      style.action,
                      style: HomeTypography.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  _RoleFlowStyle _styleFor(UserRole role) {
    switch (role) {
      case UserRole.engelli:
        return _RoleFlowStyle(
          title:
              'Çevrende sana destek olmaya hazır $activeVolunteerCount Aktif Gönüllü var',
          action: 'Haritada Gör',
          icon: Icons.volunteer_activism_rounded,
          gradientColors: const [Color(0xFF0D9488), Color(0xFF06B6D4)],
        );
      case UserRole.normal:
        return const _RoleFlowStyle(
          title: 'Toplulukta yeni odalara katıl, dayanışmayı büyüt.',
          action: 'Topluluğa Git',
          icon: Icons.groups_rounded,
          gradientColors: [Color(0xFF2563EB), Color(0xFF6366F1)],
        );
      case UserRole.gonullu:
        return _RoleFlowStyle(
          title:
              'Yakınında (250m) refakat/yardım talebinde bulunan bir engelli kullanıcı var!',
          action: 'Haritada Gör',
          icon: Icons.warning_amber_rounded,
          gradientColors: const [Color(0xFFEA580C), Color(0xFFEF4444)],
        );
      case UserRole.isletme:
        return _RoleFlowStyle(
          title:
              'Mekanınızın erişilebilirlik bilgilerini güncel tutarak engelsiz haritada öne çıkın',
          action: 'Profilde düzenle',
          icon: Icons.storefront_rounded,
          gradientColors: const [Color(0xFF4F46E5), Color(0xFF6366F1)],
        );
      case UserRole.misafir:
        return _RoleFlowStyle(
          title: '',
          action: '',
          icon: Icons.lock_rounded,
          gradientColors: const [Color(0xFF94A3B8), Color(0xFF64748B)],
        );
    }
  }
}

class _RoleFlowStyle {
  const _RoleFlowStyle({
    required this.title,
    required this.action,
    required this.icon,
    required this.gradientColors,
  });

  final String title;
  final String action;
  final IconData icon;
  final List<Color> gradientColors;
}
