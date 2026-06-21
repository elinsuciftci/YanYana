import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yanyana_p/features/donation/models/donation_model.dart';

class DonationService {
  DonationService._();
  static final DonationService instance = DonationService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _campaignsRef =>
      _db.collection('campaigns');

  CollectionReference<Map<String, dynamic>> get _sponsorsRef =>
      _db.collection('sponsors');

  CollectionReference<Map<String, dynamic>> get _donationsRef =>
      _db.collection('donations');

  // ─── Kampanya Okuma ───────────────────────────────────────────────────────

  Stream<List<DonationCampaign>> streamPublicCampaigns() {
    return _campaignsRef
        .where('status', whereIn: ['active', 'completed'])
        .snapshots()
        .map((snap) {
          final list = snap.docs.map(DonationCampaign.fromFirestore).toList();
          list.sort((a, b) {
            final ta = a.createdAt?.millisecondsSinceEpoch ?? 0;
            final tb = b.createdAt?.millisecondsSinceEpoch ?? 0;
            return tb.compareTo(ta);
          });
          return list;
        });
  }

  Stream<List<DonationCampaign>> streamAllCampaigns() {
    return _campaignsRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(DonationCampaign.fromFirestore).toList());
  }

  // ─── Kampanya Yazma ───────────────────────────────────────────────────────

  Future<String> createCampaign({
    required String title,
    required String description,
    required double targetAmount,
    required DateTime endDate,
    required String creatorId,
    required String creatorName,
    String? coverImageUrl,
  }) async {
    final campaign = DonationCampaign(
      id: '',
      title: title,
      description: description,
      targetAmount: targetAmount,
      endDate: endDate,
      creatorId: creatorId,
      creatorName: creatorName,
      coverImageUrl: coverImageUrl,
      status: CampaignStatus.pending,
    );

    final docRef = await _campaignsRef.add(campaign.toFirestore());
    return docRef.id;
  }

  Future<void> approveCampaign(String campaignId) async {
    await _campaignsRef.doc(campaignId).update({
      'status': 'active',
      'approvedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rejectCampaign(String campaignId) async {
    await _campaignsRef.doc(campaignId).update({
      'status': 'rejected',
      'rejectedAt': FieldValue.serverTimestamp(),
    });
  }

  // ─── Bağış İşlemi (Transaction + otomatik tamamlama) ─────────────────────

  /// Bağış yap: donations koleksiyonuna kayıt + campaign.collectedAmount artır.
  /// Eğer toplanan tutar hedefe ulaşırsa kampanya otomatik olarak 'completed' yapılır.
  Future<void> makeDonation({
    required String campaignId,
    required String userId,
    required String userName,
    required double amount,
  }) async {
    await _db.runTransaction((tx) async {
      // Kampanya anlık verisini oku
      final campaignRef = _campaignsRef.doc(campaignId);
      final campaignSnap = await tx.get(campaignRef);
      if (!campaignSnap.exists) throw Exception('Kampanya bulunamadı.');

      final data = campaignSnap.data()!;
      final currentCollected = (data['collectedAmount'] as num?)?.toDouble() ?? 0.0;
      final targetAmount = (data['targetAmount'] as num?)?.toDouble() ?? 0.0;
      final newCollected = currentCollected + amount;

      // Bağış kaydı
      final donationRef = _donationsRef.doc();
      tx.set(donationRef, {
        'campaignId': campaignId,
        'userId': userId,
        'userName': userName,
        'amount': amount,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Kampanya güncelleme: toplanan tutar + hedefe ulaşılırsa status=completed
      final Map<String, dynamic> updateData = {
        'collectedAmount': newCollected,
      };
      if (targetAmount > 0 && newCollected >= targetAmount) {
        updateData['status'] = 'completed';
        updateData['completedAt'] = FieldValue.serverTimestamp();
      }
      tx.update(campaignRef, updateData);
    });
  }

  // ─── Sponsor Okuma ────────────────────────────────────────────────────────

  Stream<List<Sponsor>> streamSponsors() {
    return _sponsorsRef.snapshots().map((snap) {
      final list = snap.docs.map(Sponsor.fromFirestore).toList();
      list.sort((a, b) => a.tier.compareTo(b.tier));
      return list;
    });
  }

  // ─── En Çok Bağış Yapanlar ────────────────────────────────────────────────

  Future<List<TopDonor>> getTopDonors() async {
    final snap = await _donationsRef.get();

    final Map<String, Map<String, dynamic>> userTotals = {};

    for (final doc in snap.docs) {
      final data = doc.data();
      final userId = data['userId'] as String? ?? 'unknown';
      final userName = data['userName'] as String? ?? 'İsimsiz Kahraman';
      final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;

      if (!userTotals.containsKey(userId)) {
        userTotals[userId] = {'name': userName, 'total': 0.0};
      }
      userTotals[userId]!['total'] =
          (userTotals[userId]!['total'] as double) + amount;
    }

    final donors = userTotals.entries.map((e) {
      return TopDonor(
        userId: e.key,
        userName: e.value['name'] as String,
        totalAmount: e.value['total'] as double,
      );
    }).toList();

    donors.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return donors.take(10).toList();
  }
}
