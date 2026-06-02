import 'package:flutter_test/flutter_test.dart';
import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/shared/models/app_user.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

AppUser _user({required String userType, String provider = 'email'}) {
  return AppUser(
    id: '1',
    name: 'Test',
    email: 't@t.com',
    authRole: AppAuthRole.user,
    userType: userType,
    disabilityType: '',
    communicationPreference: '',
    interests: const [],
    points: 10,
    badges: const [],
    provider: provider,
  );
}

void main() {
  test('resolver maps user types to roles', () {
    expect(
      UserRoleResolver.fromUser(_user(userType: AppUserType.disabledUser)),
      UserRole.engelli,
    );
    expect(
      UserRoleResolver.fromUser(_user(userType: AppUserType.volunteer)),
      UserRole.gonullu,
    );
    expect(
      UserRoleResolver.fromUser(_user(userType: AppUserType.business)),
      UserRole.isletme,
    );
    expect(
      UserRoleResolver.fromUser(_user(userType: AppUserType.regularUser)),
      UserRole.normal,
    );
    expect(
      UserRoleResolver.fromUser(
        _user(userType: AppUserType.regularUser, provider: 'anonymous'),
      ),
      UserRole.misafir,
    );
  });

  test('role capabilities', () {
    expect(UserRole.engelli.showsPhysioCard, isTrue);
    expect(UserRole.normal.showsPhysioCard, isFalse);
    expect(UserRole.gonullu.showsPhysioCard, isFalse);
    expect(UserRole.misafir.showsRoleFlowCard, isFalse);
    expect(UserRole.gonullu.sosDialsEmergencyLine, isTrue);
    expect(UserRole.engelli.sosDialsEmergencyLine, isFalse);
    expect(UserRole.normal.sosDialsEmergencyLine, isFalse);
  });
}
