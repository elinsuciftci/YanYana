import 'package:flutter/material.dart';
import 'package:yanyana_p/core/auth/account_approval_guard.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

/// Gönüllü / işletme — admin `isApproved == false` iken tam sayfa bekleme ekranı.
class PendingApprovalScreen extends StatefulWidget {
  const PendingApprovalScreen({
    super.key,
    required this.onApproved,
  });

  /// Profil yenilendiğinde ve onay verildiyse üst shell yeniden yönlendirir.
  final VoidCallback onApproved;

  @override
  State<PendingApprovalScreen> createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends State<PendingApprovalScreen> {
  bool _checking = false;
  String? _statusHint;

  UserRole get _role =>
      UserRoleResolver.fromUser(AuthService.instance.currentUser);

  String get _roleLabel {
    switch (_role) {
      case UserRole.gonullu:
        return 'Gönüllü başvurunuz';
      case UserRole.isletme:
        return 'İşletme kaydınız';
      default:
        return 'Başvurunuz';
    }
  }

  Future<void> _checkStatus() async {
    setState(() {
      _checking = true;
      _statusHint = null;
    });
    try {
      await AuthService.instance.refreshCurrentUser();
      final user = AuthService.instance.currentUser;
      if (!mounted) return;
      if (!AccountApprovalGuard.isPendingApproval(user)) {
        widget.onApproved();
        return;
      }
      setState(() {
        _statusHint =
            'Henüz onaylanmadı. Admin ekibimiz incelemeyi sürdürüyor.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statusHint = 'Durum alınamadı. Bağlantınızı kontrol edip tekrar deneyin.';
      });
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _signOut() async {
    await AuthService.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: YanYanaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _signOut,
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 2),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: YanYanaColors.primary.withValues(alpha: 0.25),
                    width: 2,
                  ),
                ),
                child: _checking
                    ? const Padding(
                        padding: EdgeInsets.all(22),
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Icon(
                        Icons.verified_user_outlined,
                        size: 44,
                        color: YanYanaColors.primary,
                      ),
              ),
              const SizedBox(height: 28),
              Text(
                'Başvurunuz İnceleniyor',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: YanYanaColors.textDark,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                _roleLabel,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: YanYanaColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Topluluk güvenliğimiz için hesabınız admin ekibimiz '
                'tarafından incelenmektedir. Onaylandığında uygulamaya '
                'tam erişim açılacaktır.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: YanYanaColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_statusHint != null) ...[
                const SizedBox(height: 16),
                Text(
                  _statusHint!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF92400E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Spacer(flex: 3),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _checking ? null : _checkStatus,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Durumu Kontrol Et'),
                  style: FilledButton.styleFrom(
                    backgroundColor: YanYanaColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
