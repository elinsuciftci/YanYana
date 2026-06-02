import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/auth_service.dart';

/// Banner shown when email/password user has not verified their email.
class EmailVerificationBanner extends StatefulWidget {
  const EmailVerificationBanner({super.key, required this.child});

  final Widget child;

  @override
  State<EmailVerificationBanner> createState() => _EmailVerificationBannerState();
}

class _EmailVerificationBannerState extends State<EmailVerificationBanner> {
  bool _sending = false;
  bool _dismissed = false;

  bool get _needsVerification {
    if (_dismissed) return false;
    final fb = AuthService.instance.firebaseUser;
    if (fb == null) return false;
    if (fb.emailVerified) return false;
    final hasPasswordProvider =
        fb.providerData.any((p) => p.providerId == 'password');
    return hasPasswordProvider && (fb.email?.isNotEmpty ?? false);
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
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
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _refresh() async {
    await AuthService.instance.firebaseUser?.reload();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_needsVerification) return widget.child;

    return Column(
      children: [
        MaterialBanner(
          backgroundColor: const Color(0xFFFFF7ED),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: const Icon(Icons.mark_email_unread_outlined),
          content: const Text(
            'E-posta adresinizi doğrulayın. Gelen kutunuzu kontrol edin.',
          ),
          actions: [
            TextButton(
              onPressed: _sending ? null : _resend,
              child: _sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Tekrar gönder'),
            ),
            TextButton(
              onPressed: _refresh,
              child: const Text('Yenile'),
            ),
            TextButton(
              onPressed: () => setState(() => _dismissed = true),
              child: const Text('Kapat'),
            ),
          ],
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}
