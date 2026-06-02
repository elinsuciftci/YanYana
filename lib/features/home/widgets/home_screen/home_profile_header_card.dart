import 'package:flutter/material.dart';
import 'package:yanyana_p/core/auth/account_approval_guard.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_typography.dart';
import 'package:yanyana_p/shared/models/app_user.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

class HomeProfileHeaderCard extends StatelessWidget {
  const HomeProfileHeaderCard({
    super.key,
    required this.user,
    required this.role,
    required this.profilePercent,
    required this.onOpenProfile,
    this.onGuestSignUp,
  });

  final AppUser? user;
  final UserRole role;
  final int profilePercent;
  final VoidCallback onOpenProfile;
  final VoidCallback? onGuestSignUp;

  bool get _isGuest => role == UserRole.misafir;

  String get _initials {
    if (_isGuest) return 'MK';
    if (role == UserRole.isletme) {
      final b = user?.businessName.trim();
      if (b != null && b.length >= 2) return b.substring(0, 2).toUpperCase();
    }
    final parts = (user?.name ?? 'SU').trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'SU';
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get _displayName {
    if (_isGuest) return 'Misafir Kullanıcı';
    if (role == UserRole.isletme) {
      final business = user?.businessName.trim();
      if (business != null && business.isNotEmpty) {
        return '$business Sahibi';
      }
      return user?.name.trim().isNotEmpty == true ? user!.name : 'İşletme';
    }
    final n = user?.name.trim();
    if (n == null || n.isEmpty) return 'Kullanıcı';
    return n;
  }

  String get _badgeLabel {
    final badges = user?.badges ?? const [];
    if (badges.isNotEmpty) return badges.first;
    return role.defaultBadgeLabel;
  }

  bool get _showVerifiedBadge =>
      AccountApprovalGuard.showsVerifiedBadge(user, role);

  String? get _businessStatusLabel {
    if (role != UserRole.isletme) return null;
    if (_showVerifiedBadge) return 'Kayıtlı işletme';
    final name = user?.businessName.trim() ?? '';
    if (name.isEmpty) return 'Onay bekleniyor';
    return 'Kayıtlı işletme';
  }

  @override
  Widget build(BuildContext context) {
    final points = user?.points ?? 0;
    final pointsText = role == UserRole.gonullu
        ? '${role.pointsLabel}: $points'
        : '$points ${role.pointsLabel}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: HomeElevation.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFF6366F1),
                foregroundImage: !_isGuest && user?.photoURL.isNotEmpty == true
                    ? NetworkImage(user!.photoURL)
                    : null,
                child: Text(
                  _initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Text(
                          'Merhaba, $_displayName',
                          style: HomeTypography.greetingTitle.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        if (_showVerifiedBadge) _VerifiedAccountBadge(),
                      ],
                    ),
                    if (!_isGuest) ...[
                      const SizedBox(height: 6),
                      if (_businessStatusLabel != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            _businessStatusLabel!,
                            style: HomeTypography.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0D9488),
                            ),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7D6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: Color(0xFFF59E0B),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                role == UserRole.gonullu
                                    ? '$pointsText • $_badgeLabel'
                                    : '$points Puan • $_badgeLabel',
                                style: HomeTypography.caption.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!_isGuest)
                IconButton(
                  onPressed: onOpenProfile,
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                  color: const Color(0xFF6366F1),
                  tooltip: 'Profile git',
                ),
            ],
          ),
          if (role == UserRole.engelli) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profil tamamlanma: %$profilePercent',
                        style: HomeTypography.caption.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: profilePercent / 100,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFE2E8F0),
                          color: const Color(0xFF22C55E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (_isGuest) ...[
            const SizedBox(height: 14),
            Material(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onGuestSignUp ?? onOpenProfile,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tüm özellikleri kullanmak için hemen kayıt ol!',
                          style: HomeTypography.cardTitle.copyWith(
                            fontSize: 14,
                            color: const Color(0xFF4338CA),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF6366F1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VerifiedAccountBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.5)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('🛡️', style: TextStyle(fontSize: 12)),
          SizedBox(width: 4),
          Text(
            'Onaylı',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF15803D),
            ),
          ),
        ],
      ),
    );
  }
}
