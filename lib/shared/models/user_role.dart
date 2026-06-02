import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/shared/models/app_user.dart';

/// Ana sayfa ve acil yardım için uygulama rolü.
enum UserRole {
  engelli,
  normal,
  gonullu,
  isletme,
  misafir,
}

/// [AppUser] / Firebase oturumundan rol çözümlemesi.
abstract final class UserRoleResolver {
  UserRoleResolver._();

  static UserRole fromUser(
    AppUser? user, {
    bool firebaseAnonymous = false,
  }) {
    if (firebaseAnonymous || user == null || user.isGuest) {
      return UserRole.misafir;
    }
    switch (AppUserType.normalize(user.userType)) {
      case AppUserType.disabledUser:
        return UserRole.engelli;
      case AppUserType.regularUser:
        return UserRole.normal;
      case AppUserType.volunteer:
        return UserRole.gonullu;
      case AppUserType.business:
        return UserRole.isletme;
      default:
        return UserRole.engelli;
    }
  }
}

extension UserRoleCapabilities on UserRole {
  bool get showsPhysioCard => this == UserRole.engelli;

  bool get showsRoleFlowCard =>
      this == UserRole.engelli ||
      this == UserRole.normal ||
      this == UserRole.gonullu ||
      this == UserRole.isletme;

  /// Acil kişiye SOS + konum (engelli) yerine 112 arama.
  bool get sosDialsEmergencyLine =>
      this == UserRole.gonullu ||
      this == UserRole.isletme ||
      this == UserRole.misafir;

  String get defaultBadgeLabel {
    switch (this) {
      case UserRole.engelli:
        return 'Görünmez Savaşçı';
      case UserRole.normal:
        return 'Birlikte Güçlüyüz';
      case UserRole.gonullu:
        return 'Yardımsever';
      case UserRole.isletme:
        return 'Erişilebilir Mekan';
      case UserRole.misafir:
        return '';
    }
  }

  String get pointsLabel {
    switch (this) {
      case UserRole.gonullu:
        return 'Gönüllülük Puanı';
      default:
        return 'Puan';
    }
  }
}
