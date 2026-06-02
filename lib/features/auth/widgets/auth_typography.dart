import 'package:flutter/material.dart';
import 'package:yanyana_p/core/theme/theme.dart';

/// Giriş / kayıt tipografi hiyerarşisi.
abstract final class AuthTypography {
  AuthTypography._();

  static const brandTitle = TextStyle(
    color: Colors.white,
    fontSize: 32,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.6,
    height: 1.1,
  );

  static const brandSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const tabLabel = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );

  static const fieldLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: YanYanaColors.textMuted,
  );

  static const link = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: YanYanaColors.primary,
  );

  static const footer = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: YanYanaColors.textMuted,
  );
}
