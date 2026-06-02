import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/services/backend_orchestrator.dart';
import 'package:yanyana_p/core/theme/theme.dart';

/// Tam ekran e-posta doğrulama bekleme durumu.
class EmailVerificationPendingPage extends StatefulWidget {
  const EmailVerificationPendingPage({super.key});

  @override
  State<EmailVerificationPendingPage> createState() =>
      _EmailVerificationPendingPageState();
}

class _EmailVerificationPendingPageState
    extends State<EmailVerificationPendingPage> {
  bool _busy = false;

  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      await AuthService.instance.sendEmailVerification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Doğrulama e-postası tekrar gönderildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is AuthException ? e.message : 'E-posta gönderilemedi.',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: YanYanaColors.sos,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkVerified() async {
    setState(() => _busy = true);
    try {
      await AuthService.instance.firebaseUser?.reload();
      if (!mounted) return;
      if (AuthService.instance.isEmailVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('E-posta doğrulandı. Hoş geldiniz!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() {});
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'E-posta henüz doğrulanmamış görünüyor. Gelen kutunuzu ve spam klasörünü kontrol edin.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    await BackendOrchestrator.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthService.instance.firebaseUser?.email ?? '';

    return Scaffold(
      backgroundColor: YanYanaColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.mark_email_unread_outlined,
                size: 72,
                color: YanYanaColors.primary.withValues(alpha: 0.9),
              ),
              const SizedBox(height: 24),
              const Text(
                'E-posta doğrulama bekleniyor',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: YanYanaColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                email.isNotEmpty
                    ? '$email adresine doğrulama bağlantısı gönderdik. Bağlantıya tıkladıktan sonra aşağıdaki butona bas.'
                    : 'E-posta adresinize doğrulama bağlantısı gönderdik.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: YanYanaColors.textMuted,
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _busy ? null : _checkVerified,
                style: FilledButton.styleFrom(
                  backgroundColor: YanYanaColors.primary,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Doğruladım, devam et'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _busy ? null : _resend,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('Doğrulama e-postasını tekrar gönder'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _busy ? null : _signOut,
                child: const Text(
                  'Çıkış yap',
                  style: TextStyle(color: YanYanaColors.sos),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
