import 'package:flutter_test/flutter_test.dart';
import 'package:yanyana_p/core/auth/account_approval_guard.dart';
import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/core/firebase/user_approval_defaults.dart';
import 'package:yanyana_p/shared/models/app_user.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

AppUser _user({
  required String userType,
  bool isApproved = true,
  String provider = 'email',
}) {
  return AppUser(
    id: '1',
    name: 'Test',
    email: 't@t.com',
    authRole: AppAuthRole.user,
    userType: userType,
    disabilityType: '',
    communicationPreference: '',
    interests: const [],
    points: 0,
    badges: const [],
    isApproved: isApproved,
    provider: provider,
  );
}

void main() {
  test('defaults: volunteer/business false when field missing', () {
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

  test('pending approval only for unapproved volunteer/business', () {
    expect(
      AccountApprovalGuard.isPendingApproval(
        _user(userType: AppUserType.disabledUser, isApproved: false),
      ),
      isFalse,
    );
    expect(
      AccountApprovalGuard.isPendingApproval(
        _user(userType: AppUserType.volunteer, isApproved: false),
      ),
      isTrue,
    );
    expect(
      AccountApprovalGuard.isPendingApproval(
        _user(userType: AppUserType.volunteer, isApproved: true),
      ),
      isFalse,
    );
  });

  test('verified badge only when approved volunteer/business', () {
    final u = _user(userType: AppUserType.business, isApproved: true);
    expect(
      AccountApprovalGuard.showsVerifiedBadge(
        u,
        UserRoleResolver.fromUser(u),
      ),
      isTrue,
    );
  });
}
