import 'package:yanyana_p/core/constants/role_constants.dart';

/// Firestore `isApproved` alanı yokken mobil varsayılan (yalnızca okuma).
abstract final class UserApprovalDefaults {
  UserApprovalDefaults._();

  static bool fromFirestoreData(
    Map<String, dynamic> data,
    String userType,
  ) {
    if (data.containsKey('isApproved')) {
      return data['isApproved'] as bool? ?? false;
    }
    final type = AppUserType.normalize(userType);
    switch (type) {
      case AppUserType.volunteer:
      case AppUserType.business:
        return false;
      default:
        return true;
    }
  }
}
