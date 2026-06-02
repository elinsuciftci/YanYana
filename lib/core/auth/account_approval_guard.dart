import 'package:yanyana_p/shared/models/app_user.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

/// Admin panelinin yazdığı `isApproved` alanına göre mobil yönlendirme (salt okunur).
abstract final class AccountApprovalGuard {
  AccountApprovalGuard._();

  static bool isPendingApproval(AppUser? user) {
    if (user == null || user.isGuest) return false;
    final role = UserRoleResolver.fromUser(user);
    if (role != UserRole.gonullu && role != UserRole.isletme) return false;
    return !user.isApproved;
  }

  static bool showsVerifiedBadge(AppUser? user, UserRole role) {
    if (user == null) return false;
    if (role != UserRole.gonullu && role != UserRole.isletme) return false;
    return user.isApproved;
  }
}
