import 'package:flutter/material.dart';
import 'package:yanyana_p/core/services/admin_notification_trigger.dart';
import 'package:yanyana_p/core/services/auth_service.dart';
import 'package:yanyana_p/core/theme/theme.dart';

/// Topluluk gönderisi / mekan yorumu şikayet akışı + admin bildirimi.
abstract final class ContentReportAction {
  ContentReportAction._();

  static Future<void> run(
    BuildContext context, {
    required String contentKind,
    String? targetId,
    String? preview,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İçeriği şikayet et'),
        content: Text(
          preview != null && preview.trim().isNotEmpty
              ? 'Bu $contentKind moderasyon ekibine iletilecek.\n\n'
                  '"${preview.trim().length > 120 ? '${preview.trim().substring(0, 120)}…' : preview.trim()}"'
              : 'Bu $contentKind moderasyon ekibine iletilecek. '
                  'İnceleme sonrası gerekli işlem yapılacaktır.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: YanYanaColors.sos),
            child: const Text('Şikayet Et'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final reporter = AuthService.instance.currentUser?.name ?? 'Misafir kullanıcı';
    await AdminNotificationTrigger.instance.notifyContentReport(
      reporterName: reporter,
      contentKind: contentKind,
      targetId: targetId,
    );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Şikayetiniz alındı. Teşekkürler.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
