import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yanyana_p/core/firebase/firebase_auth_errors.dart';
import 'package:yanyana_p/core/firebase/firestore_collections.dart';
import 'package:yanyana_p/shared/models/post_comment.dart';

/// Firestore CRUD — dertlesme_posts/{postId}/comments subcollection.
class DertlesmeCommentService {
  DertlesmeCommentService._();

  static final DertlesmeCommentService instance = DertlesmeCommentService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _comments(String postId) =>
      _db
          .collection(FirestoreCollections.dertlesmePosts)
          .doc(postId)
          .collection('comments');

  // ── Gerçek zamanlı yorum akışı ─────────────────────────
  Stream<List<PostComment>> streamComments(String postId) {
    return _comments(postId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => PostComment.fromDoc(doc, postId)).toList());
  }

  // ── Yorum ekle ─────────────────────────────────────────
  Future<void> addComment({
    required String postId,
    required String authorId,
    required String authorName,
    required String text,
  }) async {
    final ref = _comments(postId).doc();
    try {
      await ref.set({
        'authorId': authorId,
        'authorName': authorName.trim(),
        'text': text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception(firebaseAuthErrorMessage(e));
    }
  }

  // ── Yorum sayısı ───────────────────────────────────────
  Future<int> getCommentCount(String postId) async {
    try {
      final snap = await _comments(postId).count().get();
      return snap.count ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
