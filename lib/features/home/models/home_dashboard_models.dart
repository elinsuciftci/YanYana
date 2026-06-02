/// Ana sayfa yerel görünüm modelleri (Firestore dışı UI özetleri).
class HomeCampaignPreview {
  const HomeCampaignPreview({
    required this.title,
    required this.raised,
    required this.goal,
  });

  final String title;
  final double raised;
  final double goal;

  double get progress => goal <= 0 ? 0 : (raised / goal).clamp(0.0, 1.0);
}

class HomeCommunityRoomPreview {
  const HomeCommunityRoomPreview({
    required this.name,
    required this.memberCount,
  });

  final String name;
  final int memberCount;
}

class HomeQuotePreview {
  const HomeQuotePreview({required this.text, required this.author});

  final String text;
  final String author;
}
