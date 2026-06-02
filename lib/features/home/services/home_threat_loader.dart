import 'dart:async';

import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/core/services/location_service.dart';
import 'package:yanyana_p/features/auth/services/threat_mode_service.dart';
import 'package:yanyana_p/shared/models/accessible_place.dart';
import 'package:yanyana_p/shared/models/app_user.dart';
import 'package:flutter/material.dart';

/// Tehdit modunda sahte dashboard verisi ve sessiz konum izleme.
class HomeThreatLoader {
  HomeThreatLoader._();

  static bool get isActive => ThreatModeService.instance.isUnderThreat;

  static List<AccessiblePlace> simulatedPlaces() => [
        AccessiblePlace(
          id: 'threat-place-1',
          externalId: '',
          source: 'simulated',
          name: 'begüm Kafe',
          category: 'Kafe',
          latitude: 41.0082,
          longitude: 28.9784,
          distance: '250 m',
          rating: 3.0,
          tags: const ['Tekerlekli Sandalye'],
          wheelchairAccessible: true,
          hasRamp: true,
          hasElevator: false,
          hasAccessibleToilet: true,
          hasQuietArea: false,
          corridorWide: true,
          userCommentCount: 0,
          color: const Color(0xFF8B5CF6),
        ),
      ];

  static AppUser simulatedUser(AppUser? base) {
    final u = base;
    return AppUser(
      id: u?.id ?? 'threat-guest',
      name: u?.name.trim().isNotEmpty == true ? u!.name : 'sezin uysal',
      email: u?.email ?? '',
      authRole: u?.authRole ?? AppAuthRole.user,
      userType: u?.userType ?? AppUserType.disabledUser,
      volunteerStatus: u?.volunteerStatus ?? VolunteerStatus.none,
      disabilityType: u?.disabilityType ?? '',
      communicationPreference: u?.communicationPreference ?? '',
      interests: u?.interests ?? const [],
      points: u?.points ?? 30,
      badges: u?.badges.isNotEmpty == true
          ? u!.badges
          : const ['Görünmez Savaşçı'],
      about: u?.about ?? '',
      accessibilityNeeds: u?.accessibilityNeeds ?? const [],
      emergencyContactName: u?.emergencyContactName ?? '',
      emergencyContactPhone: u?.emergencyContactPhone ?? '',
      isApproved: u?.isApproved ?? true,
    );
  }

  static Timer? startSilentLocationWatch(LocationService locationService) {
    if (!isActive) return null;
    return Timer.periodic(const Duration(minutes: 2), (_) async {
      try {
        await locationService.getCurrentPosition();
      } catch (_) {}
    });
  }
}
