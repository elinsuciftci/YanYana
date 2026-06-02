import 'package:yanyana_p/core/services/auth_service.dart';

/// E-posta/şifre ile kayıt olan ve henüz doğrulamamış kullanıcılar için kısıtlar.
class EmailVerificationGuard {
  EmailVerificationGuard._();

  static bool get needsEmailVerification {
    final fb = AuthService.instance.firebaseUser;
    if (fb == null) return false;
    if (fb.emailVerified) return false;
    final isPasswordUser =
        fb.providerData.any((p) => p.providerId == 'password');
    return isPasswordUser && (fb.email?.isNotEmpty ?? false);
  }

  static bool get canUseCriticalFeatures => !needsEmailVerification;
}
