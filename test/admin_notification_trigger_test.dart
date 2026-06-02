import 'package:flutter_test/flutter_test.dart';
import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/core/firebase/user_approval_defaults.dart';
import 'package:yanyana_p/core/utils/registration_admin_notify.dart';

void main() {
  test('volunteer without isApproved field triggers notify path defaults', () {
    expect(
      UserApprovalDefaults.fromFirestoreData(
        const {},
        AppUserType.volunteer,
      ),
      isFalse,
    );
    expect(
      UserApprovalDefaults.fromFirestoreData(
        const {},
        AppUserType.disabledUser,
      ),
      isTrue,
    );
  });

  test('RegistrationAdminNotify skips approved volunteer snapshot', () async {
    await RegistrationAdminNotify.maybeNotifyPendingApproval(
      userId: 'u1',
      userName: 'Ali',
      userType: AppUserType.volunteer,
      firestoreSnapshot: const {'isApproved': true},
    );
    // No throw — Firestore may fail in test env; logic branch skipped.
  });
}
