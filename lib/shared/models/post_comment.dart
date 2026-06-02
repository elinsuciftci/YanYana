import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yanyana_p/core/firebase/firestore_utils.dart';

/// Dertleşme gönderisine yapılan yorum.
class PostComment {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String text;
  final DateTime createdAt;

  const PostComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
  });

  factory PostComment.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    String postId,
  ) {
    final data = doc.data();
    return PostComment(
      id: doc.id,
      postId: postId,
      authorId: data['authorId'] as String? ?? '',
      authorName: data['authorName'] as String? ?? 'Kullanıcı',
      text: data['text'] as String? ?? '',
      createdAt: parseFirestoreDate(data['createdAt']),
    );
  }
}
