import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/core/firebase/user_approval_defaults.dart';
import 'package:yanyana_p/core/services/admin_notification_trigger.dart';

/// Kayıt sonrası gönüllü / işletme onay talebi admin bildirimi (salt okunur varsayılan).
abstract final class RegistrationAdminNotify {
  RegistrationAdminNotify._();

  static Future<void> maybeNotifyPendingApproval({
    required String userId,
    required String userName,
    required String userType,
    Map<String, dynamic>? firestoreSnapshot,
  }) async {
    final type = AppUserType.normalize(userType);
    if (type != AppUserType.volunteer && type != AppUserType.business) {
      return;
    }

    final data = firestoreSnapshot ?? const <String, dynamic>{};
    final isApproved = UserApprovalDefaults.fromFirestoreData(data, type);
    if (isApproved) return;

    await AdminNotificationTrigger.instance.notifyVerificationRequest(
      userId: userId,
      userName: userName,
      roleLabel: AppUserType.label(type),
    );
  }
}
