import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/admin_notification_trigger.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/theme/theme.dart';
import 'package:yanyana_p/features/home/home_elevation.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/widgets/scale_tap_wrapper.dart';

/// Giriş ekranında formdan bağımsız acil yardım çubuğu.
class LoginEmergencySosBar extends StatelessWidget {
  const LoginEmergencySosBar({
    super.key,
    this.onGuestContinue,
    this.loading = false,
  });

  final VoidCallback? onGuestContinue;
  final bool loading;

  Future<void> _onPressed(BuildContext context) async {
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Acil yardım'),
        content: const Text(
          'Gerçek bir acil durumdaysanız 112\'yi arayın.\n\n'
          'Uygulama üzerinden SOS için misafir olarak devam edebilir veya '
          'giriş yaparak güvenilir kişinize bildirim gönderebilirsiniz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kapat'),
          ),
          if (onGuestContinue != null)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'guest'),
              child: const Text('Misafir devam'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'guest_sos'),
            style: FilledButton.styleFrom(
              backgroundColor: HomePalette.softCoral,
            ),
            child: const Text('Misafir SOS'),
          ),
        ],
      ),
    );

    if (!context.mounted || action == null) return;

    if (action == 'guest' && onGuestContinue != null) {
      onGuestContinue!();
      return;
    }

    if (action == 'guest_sos') {
      await AdminNotificationTrigger.instance.notifyEmergencySignal(
        detail: 'Giriş yapmadan anonim SOS tetiklendi.',
      );
      try {
        await AuthService.instance.signInAnonymouslyAsGuest();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Misafir oturumu açıldı. Profilden acil kişi ekleyerek SOS kullanabilirsiniz.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } on AuthException catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: YanYanaColors.sos,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
      child: ScaleTapWrapper(
        onTap: loading ? null : () => _onPressed(context),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: YanYanaColors.sosLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: HomePalette.softCoral.withValues(alpha: 0.35),
            ),
            boxShadow: HomeElevation.tile,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: HomePalette.softCoral.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sos_rounded,
                  color: HomePalette.softCoral,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Giriş yapmadan SOS / Acil yardım',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: HomePalette.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '112 veya sınırlı misafir acil destek',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: HomePalette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: HomePalette.softCoral.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
