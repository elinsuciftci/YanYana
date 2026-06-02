import 'package:flutter/material.dart';
import 'package:yanyana_p/core/auth/email_verification_guard.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/features/home/home_palette.dart';

class EmailVerifyHomeCard extends StatelessWidget {
  const EmailVerifyHomeCard({super.key, required this.onSendVerification});

  final VoidCallback onSendVerification;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HomePalette.softYellow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.mark_email_unread_outlined, color: Color(0xFFD97706)),
              SizedBox(width: 10),
              Text(
                'E-postanı doğrula',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: HomePalette.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Hesabını güvenli hale getirmek ve SOS gibi kritik özellikleri kullanmak için e-posta adresini doğrula.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: HomePalette.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: onSendVerification,
            child: const Text('Doğrulama e-postası gönder'),
          ),
        ],
      ),
    );
  }
}

/// Snackbar helper for verification send result.
Future<void> sendVerificationFromHome(BuildContext context) async {
  try {
    await AuthService.instance.sendEmailVerification();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Doğrulama e-postası gönderildi.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          e is AuthException ? e.message : 'E-posta gönderilemedi.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
