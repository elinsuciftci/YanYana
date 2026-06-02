import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// 112 acil hat — gönüllü, işletme ve misafir SOS akışı.
abstract final class EmergencyDialer {
  EmergencyDialer._();

  static const emergencyNumber = '112';

  static Future<bool> dial112(BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: emergencyNumber);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showFallback(context);
      }
      return launched;
    } catch (_) {
      if (context.mounted) _showFallback(context);
      return false;
    }
  }

  static void _showFallback(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('112 araması bu cihazda açılamadı. Lütfen manuel arayın.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
