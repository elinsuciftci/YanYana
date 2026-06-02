import 'package:flutter/material.dart';
import 'package:yanyana_p/core/utils/emergency_dialer.dart';
import 'package:yanyana_p/features/auth/services/threat_mode_service.dart';
import 'package:yanyana_p/features/home/services/emergency_sos_flow.dart';
import 'package:yanyana_p/shared/models/user_role.dart';

/// Role göre SOS: engelli → acil kişi + konum; diğerleri → 112.
abstract final class HomeSosHandler {
  HomeSosHandler._();

  static Future<void> handle(
    BuildContext context,
    UserRole role, {
    void Function(String message, {bool error})? onMessage,
  }) async {
    if (ThreatModeService.instance.isUnderThreat) {
      onMessage?.call('Acil iletişim gönderildi (güvenli mod).');
      return;
    }

    if (role.sosDialsEmergencyLine) {
      await EmergencyDialer.dial112(context);
      return;
    }

    await EmergencySosFlow.run(context, onMessage: onMessage);
  }
}
