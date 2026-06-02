import 'package:flutter_test/flutter_test.dart';
import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/features/home/main_tabs.dart';
import 'package:yanyana_p/features/home/services/recommendation_engine.dart';
import 'package:yanyana_p/shared/models/app_user.dart';

void main() {
  const engine = RecommendationEngine();

  AppUser user({
    bool emergency = false,
    String volunteerStatus = 'none',
  }) {
    return AppUser(
      id: 'u1',
      email: 'test@test.com',
      name: 'Test',
      authRole: 'user',
      disabilityType: '',
      communicationPreference: '',
      interests: const [],
      points: 0,
      badges: const [],
      emergencyContactName: emergency ? 'Ali' : '',
      emergencyContactPhone: emergency ? '05551234567' : '',
      volunteerStatus: volunteerStatus,
    );
  }

  test('missing emergency contact is high priority', () {
    final recs = engine.build(
      user: user(),
      profileCompletion: 0.5,
      hasJoinedCommunity: false,
      hasPlaces: false,
      locationPermissionGranted: true,
      emailVerified: true,
    );
    expect(recs.first.title, 'Acil kişi ekle');
    expect(recs.first.priority, 2);
  });

  test('email not verified is top priority', () {
    final recs = engine.build(
      user: user(emergency: true),
      profileCompletion: 1,
      hasJoinedCommunity: true,
      hasPlaces: true,
      locationPermissionGranted: true,
      emailVerified: false,
    );
    expect(recs.first.title, 'E-postanı doğrula');
  });

  test('low profile completion recommends profile tab', () {
    final recs = engine.build(
      user: user(emergency: true),
      profileCompletion: 0.4,
      hasJoinedCommunity: true,
      hasPlaces: true,
      locationPermissionGranted: true,
      emailVerified: true,
    );
    final profileRec = recs.firstWhere((r) => r.title.contains('Profil'));
    expect(profileRec.tabIndex, MainTabs.profile);
  });

  test('volunteer pending shows status recommendation', () {
    final recs = engine.build(
      user: user(emergency: true),
      profileCompletion: 1,
      hasJoinedCommunity: true,
      hasPlaces: true,
      locationPermissionGranted: true,
      emailVerified: true,
      volunteerStatus: VolunteerStatus.pending,
    );
    expect(
      recs.any((r) => r.title.contains('Gönüllü başvurun inceleniyor')),
      isTrue,
    );
  });
}
