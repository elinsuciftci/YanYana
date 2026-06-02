import 'package:flutter/material.dart';
import 'package:yanyana_p/core/auth/email_verification_guard.dart';
import 'package:yanyana_p/core/services/backend_orchestrator.dart';
import 'package:yanyana_p/core/services/location_service.dart';
import 'package:yanyana_p/features/home/home_palette.dart';
import 'package:yanyana_p/features/home/trusted_contacts_page.dart';

/// Paylaşılan SOS onay + tetikleme akışı (ana sayfa ve alt menü FAB).
class EmergencySosFlow {
  EmergencySosFlow._();

  static Future<void> run(
    BuildContext context, {
    BackendOrchestrator? backend,
    LocationService? locationService,
    void Function(String message, {bool error})? onMessage,
  }) async {
    final orchestrator = backend ?? BackendOrchestrator.instance;
    final locator = locationService ?? const LocationService();

    if (!EmailVerificationGuard.canUseCriticalFeatures) {
      _notify(
        context,
        onMessage,
        'SOS için önce e-posta adresinizi doğrulayın.',
        error: true,
      );
      return;
    }

    final user = orchestrator.currentUser;
    if (user != null && !user.hasEmergencyContact) {
      final goAdd = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Acil kişi gerekli'),
          content: const Text(
            'SOS göndermek için önce güvenilir bir acil kişi eklemelisin.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('İptal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Kişi ekle'),
            ),
          ],
        ),
      );
      if (goAdd == true && context.mounted) {
        await Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const TrustedContactsPage(),
          ),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('SOS isteği gönderilsin mi?'),
        content: const Text(
          'Acil destek isteğin güvenilir kişine iletilmek üzere kaydedilecek. '
          'Konumun paylaşılabilir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: HomePalette.softCoral,
            ),
            child: const Text('Gönder'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    double? lat;
    double? lng;
    try {
      final pos = await locator.getCurrentPosition();
      lat = pos.latitude;
      lng = pos.longitude;
    } on LocationFailure catch (e) {
      if (context.mounted) {
        _notify(context, onMessage, e.message, error: true);
      }
    } catch (_) {
      if (context.mounted) {
        _notify(
          context,
          onMessage,
          'Konum alınamadı. Lütfen konum iznini kontrol edin.',
          error: true,
        );
      }
    }

    if (!context.mounted) return;

    try {
      await orchestrator.triggerSOS(
        source: 'global_nav',
        latitude: lat,
        longitude: lng,
        note: lat == null ? 'Konum paylaşılamadı' : null,
      );
      if (!context.mounted) return;
      _notify(context, onMessage, 'SOS isteği başarıyla oluşturuldu.');
    } catch (e) {
      if (!context.mounted) return;
      final msg = e is StateError
          ? e.message
          : 'SOS isteği gönderilemedi. Lütfen tekrar deneyin.';
      _notify(context, onMessage, msg, error: true);
    }
  }

  static void _notify(
    BuildContext context,
    void Function(String message, {bool error})? onMessage,
    String text, {
    bool error = false,
  }) {
    if (onMessage != null) {
      onMessage(text, error: error);
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? HomePalette.softCoral : HomePalette.textDark,
      ),
    );
  }
}
