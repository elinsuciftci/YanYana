import 'package:yanyana_p/core/constants/role_constants.dart';
import 'package:yanyana_p/features/home/main_tabs.dart';
import 'package:yanyana_p/shared/models/app_user.dart';

class HomeRecommendation {
  const HomeRecommendation({
    required this.title,
    required this.description,
    required this.iconName,
    required this.priority,
    this.tabIndex,
  });

  final String title;
  final String description;
  final String iconName;
  final int priority;
  final int? tabIndex;
}

/// Öncelikli ana sayfa önerileri (saf Dart — widget bağımsız).
class RecommendationEngine {
  const RecommendationEngine();

  List<HomeRecommendation> build({
    required AppUser? user,
    required double profileCompletion,
    required bool hasJoinedCommunity,
    required bool hasPlaces,
    required bool locationPermissionGranted,
    bool emailVerified = true,
    String? volunteerStatus,
  }) {
    final list = <HomeRecommendation>[];

    if (!emailVerified) {
      list.add(
        const HomeRecommendation(
          priority: 1,
          title: 'E-postanı doğrula',
          description:
              'Hesabını güvenli hale getirmek ve tüm özellikleri kullanmak için e-posta adresini doğrula.',
          iconName: 'email',
        ),
      );
    }

    if (user != null && !user.hasEmergencyContact) {
      list.add(
        const HomeRecommendation(
          priority: 2,
          title: 'Acil kişi ekle',
          description: 'SOS ve güvenli arama için acil durum kişisi gerekli.',
          iconName: 'emergency',
        ),
      );
    }

    if (!locationPermissionGranted) {
      list.add(
        const HomeRecommendation(
          priority: 3,
          title: 'Konum iznini aktif et',
          description: 'SOS isteğinde konum paylaşımı için izin ver.',
          iconName: 'location',
        ),
      );
    }

    if (user != null && profileCompletion < 0.85) {
      list.add(
        HomeRecommendation(
          priority: 4,
          title: 'Profilini tamamla',
          description:
              'Profil tamamlanma: %${(profileCompletion * 100).round()}. Tercihlerini ekleyerek desteği kişiselleştir.',
          iconName: 'profile',
          tabIndex: MainTabs.profile,
        ),
      );
    }

    if (volunteerStatus == VolunteerStatus.pending) {
      list.add(
        const HomeRecommendation(
          priority: 5,
          title: 'Gönüllü başvurun inceleniyor',
          description:
              'Başvurun alındı. Onay sonrası gönüllü özellikleri açılacaktır.',
          iconName: 'volunteer',
          tabIndex: MainTabs.profile,
        ),
      );
    }

    if (!hasJoinedCommunity) {
      list.add(
        const HomeRecommendation(
          priority: 6,
          title: 'Topluluğa katıl',
          description: 'Paylaşımları oku veya ilk gönderiyi sen yap.',
          iconName: 'community',
          tabIndex: MainTabs.community,
        ),
      );
    }

    if (!hasPlaces) {
      list.add(
        const HomeRecommendation(
          priority: 7,
          title: 'İlk mekan değerlendirmesini yap',
          description: 'Bildiğin erişilebilir bir yeri haritaya ekle.',
          iconName: 'place',
          tabIndex: MainTabs.map,
        ),
      );
    }

    list.sort((a, b) => a.priority.compareTo(b.priority));
    return list.take(5).toList();
  }
}
