import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:local_auth/local_auth.dart';

/// Cihaz biyometrik doğrulaması (mobil). Web'de desteklenmez.
class BiometricAuthHelper {
  BiometricAuthHelper._();

  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      final can = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();
      return can || supported;
    } catch (_) {
      return false;
    }
  }

  static Future<BiometricType?> preferredType() async {
    if (!await isAvailable()) return null;
    try {
      final types = await _auth.getAvailableBiometrics();
      if (types.contains(BiometricType.face)) return BiometricType.face;
      if (types.contains(BiometricType.fingerprint)) {
        return BiometricType.fingerprint;
      }
      if (types.contains(BiometricType.strong)) {
        return BiometricType.fingerprint;
      }
      return types.isNotEmpty ? types.first : null;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> authenticate() async {
    if (kIsWeb) return false;
    try {
      if (!await isAvailable()) return false;
      return _auth.authenticate(
        localizedReason: 'YanYana hesabına güvenli giriş için doğrulayın',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
