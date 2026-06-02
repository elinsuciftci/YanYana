import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:yanyana_p/core/firebase/firestore_collections.dart';

/// Admin panelinin dinlediği `admin_notifications` koleksiyonuna yazar (mobil tetikleyici).
class AdminNotificationTrigger {
  AdminNotificationTrigger._();

  static final AdminNotificationTrigger instance = AdminNotificationTrigger._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection(FirestoreCollections.adminNotifications);

  Future<void> notifyContentReport({
    required String reporterName,
    String contentKind = 'içerik',
    String? targetId,
  }) async {
    final name = reporterName.trim().isEmpty ? 'Bir kullanıcı' : reporterName.trim();
    await _write(
      type: 'report',
      title: 'İçerik Şikayeti',
      message: '$name bir $contentKind şikayet etti.',
      status: 'pending',
      extra: {
        if (targetId != null && targetId.isNotEmpty) 'targetId': targetId,
        'contentKind': contentKind,
        'reporterName': name,
      },
    );
  }

  Future<void> notifyVerificationRequest({
    required String userName,
    required String roleLabel,
    String? userId,
  }) async {
    final name = userName.trim().isEmpty ? 'Yeni kullanıcı' : userName.trim();
    await _write(
      type: 'verification_request',
      title: 'Yeni Onay Talebi',
      message: '$name isimli yeni $roleLabel onay bekliyor.',
      status: 'pending',
      extra: {
        if (userId != null && userId.isNotEmpty) 'userId': userId,
        'roleLabel': roleLabel,
        'userName': name,
      },
    );
  }

  Future<void> notifyEmergencySignal({String? detail}) async {
    final suffix = detail?.trim();
    final message = suffix == null || suffix.isEmpty
        ? 'Kullanıcı tehlike altında giriş yaptı veya anonim SOS tetikledi.'
        : 'Kullanıcı tehlike altında giriş yaptı veya anonim SOS tetikledi. ($suffix)';
    await _write(
      type: 'emergency',
      title: '🚨 ACİL DURUM SİNYALİ',
      message: message,
      status: 'active',
      extra: {
        if (suffix != null && suffix.isNotEmpty) 'detail': suffix,
      },
    );
  }

  Future<void> _write({
    required String type,
    required String title,
    required String message,
    required String status,
    Map<String, dynamic>? extra,
  }) async {
    try {
      final ref = _collection.doc();
      await ref.set({
        'id': ref.id,
        'type': type,
        'title': title,
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'status': status,
        if (extra != null) ...extra,
      });
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AdminNotificationTrigger: yazılamadı — $e\n$st');
      }
    }
  }
}
