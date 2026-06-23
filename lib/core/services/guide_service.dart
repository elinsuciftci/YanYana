import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yanyana_p/features/guide/models/guide_model.dart';

class GuideService {
  GuideService._();
  static final GuideService instance = GuideService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _guidesRef =>
      _db.collection('guides');

  // guide_likes/{guideId}/likedBy/{userId} → { likedAt: Timestamp }
  CollectionReference<Map<String, dynamic>> _likesRef(String guideId) =>
      _guidesRef.doc(guideId).collection('likedBy');

  // user_guide_progress/{userId}/guides/{guideId}
  DocumentReference<Map<String, dynamic>> _progressRef(
          String userId, String guideId) =>
      _db
          .collection('user_guide_progress')
          .doc(userId)
          .collection('guides')
          .doc(guideId);

  // ─── Okuma ────────────────────────────────────────────────────────────────

  /// Normal kullanıcılar için: sadece onaylanmış rehberler
  Stream<List<Guide>> streamApprovedGuides() {
    return _guidesRef
        .where('isApproved', isEqualTo: true)
        .snapshots()
        .map((snap) {
          final guides = snap.docs.map(Guide.fromFirestore).toList();
          guides.sort((a, b) {
            final ta = a.createdAt?.millisecondsSinceEpoch ?? 0;
            final tb = b.createdAt?.millisecondsSinceEpoch ?? 0;
            return tb.compareTo(ta);
          });
          return guides;
        });
  }

  /// Moderatör/Admin için: tüm rehberler (onaylı + beklemede)
  Stream<List<Guide>> streamAllGuides() {
    return _guidesRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(Guide.fromFirestore).toList());
  }

  /// Tek rehber detayını stream olarak getir
  Stream<Guide?> streamGuide(String guideId) {
    return _guidesRef.doc(guideId).snapshots().map((snap) {
      if (!snap.exists) return null;
      return Guide.fromFirestore(snap);
    });
  }

  // ─── Beğeni (1 kullanıcı = 1 beğeni, toggle) ─────────────────────────────

  /// Beğeniyi aç/kapat — idempotent toggle.
  /// Döner: true → beğenildi, false → geri alındı
  Future<bool> toggleLike(String guideId, String userId) async {
    final likeDoc = _likesRef(guideId).doc(userId);
    final guideDoc = _guidesRef.doc(guideId);

    return _db.runTransaction<bool>((tx) async {
      final likeSnap = await tx.get(likeDoc);
      if (likeSnap.exists) {
        // Zaten beğenmiş → geri al
        tx.delete(likeDoc);
        tx.update(guideDoc, {'likes': FieldValue.increment(-1)});
        return false;
      } else {
        // Beğen
        tx.set(likeDoc, {'likedAt': FieldValue.serverTimestamp()});
        tx.update(guideDoc, {'likes': FieldValue.increment(1)});
        return true;
      }
    });
  }

  /// Kullanıcının rehberi beğenip beğenmediğini dinle
  Stream<bool> streamHasUserLiked(String guideId, String userId) {
    return _likesRef(guideId)
        .doc(userId)
        .snapshots()
        .map((snap) => snap.exists);
  }

  // ─── Adım İlerleme ────────────────────────────────────────────────────────

  /// Adım tamamlama durumunu Firestore'a yaz
  Future<void> saveStepProgress({
    required String userId,
    required String guideId,
    required String stepId,
    required bool isCompleted,
    required int totalSteps,
  }) async {
    final ref = _progressRef(userId, guideId);
    await ref.set({
      'steps': {stepId: isCompleted},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Tamamlanan adımları say ve rehberi tamamlandı olarak işaretle
    final snap = await ref.get();
    final steps = (snap.data()?['steps'] as Map<String, dynamic>?) ?? {};
    final completedCount = steps.values.where((v) => v == true).length;

    if (completedCount >= totalSteps && totalSteps > 0) {
      await ref.set({
        'completedAt': FieldValue.serverTimestamp(),
        'isCompleted': true,
      }, SetOptions(merge: true));
    } else {
      await ref.set({
        'isCompleted': false,
        'completedAt': null,
      }, SetOptions(merge: true));
    }
  }

  /// Kullanıcının bir rehberdeki ilerleme verisini gerçek zamanlı dinle.
  /// Döner: Map (stepId -&gt; bool)
  Stream<Map<String, dynamic>> streamUserProgress(
      String userId, String guideId) {
    return _progressRef(userId, guideId).snapshots().map((snap) {
      if (!snap.exists) return {};
      return snap.data() ?? {};
    });
  }

  // ─── Yazma ────────────────────────────────────────────────────────────────

  /// Gönüllü/Moderatör yeni rehber oluşturur (isApproved = false)
  Future<String> createGuide({
    required String title,
    required String description,
    required GuideCategory category,
    required List<Map<String, String>> steps,
    required String authorId,
    required String authorName,
    required String authorRole,
    String? coverImageUrl,
  }) async {
    final guideSteps = steps.asMap().entries.map((e) {
      return GuideStep(
        id: 'step_${e.key}',
        title: e.value['title'] ?? '',
        description: e.value['description'] ?? '',
      );
    }).toList();

    final guide = Guide(
      id: '',
      title: title,
      description: description,
      category: category,
      steps: guideSteps,
      authorId: authorId,
      authorName: authorName,
      authorRole: authorRole,
      coverImageUrl: coverImageUrl,
      isApproved: false,
    );

    final docRef = await _guidesRef.add(guide.toFirestore());
    return docRef.id;
  }

  /// Moderatör/Admin rehberi onaylar
  Future<void> approveGuide(String guideId) async {
    await _guidesRef.doc(guideId).update({
      'isApproved': true,
      'approvedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Moderatör/Admin rehberi reddeder (siler)
  Future<void> rejectGuide(String guideId) async {
    await _guidesRef.doc(guideId).delete();
  }
}
