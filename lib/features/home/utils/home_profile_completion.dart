import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/shared/models/app_user.dart';

/// Engelli kullanıcı profil tamamlanma yüzdesi (0–100).
abstract final class HomeProfileCompletion {
  HomeProfileCompletion._();

  static int percent(AppUser? user) {
    if (user == null) return 0;
    var filled = 0;
    const total = 5;
    if (user.name.trim().isNotEmpty) filled++;
    if (user.about.trim().isNotEmpty) filled++;
    if (user.hasEmergencyContact) filled++;
    if (user.disabilityType.trim().isNotEmpty ||
        user.userType == AppUserType.volunteer) {
      filled++;
    }
    if (user.interests.isNotEmpty) filled++;
    return ((filled / total) * 100).round().clamp(0, 100);
  }
}
