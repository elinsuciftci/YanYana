import 'package:flutter/material.dart';

/// Yumuşak kart gölgeleri — yalnızca ana sayfa / alt menü.
abstract final class HomeElevation {
  HomeElevation._();

  static List<BoxShadow> get card => const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get tile => const [
        BoxShadow(
          color: Color(0x05000000),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ];

  static List<BoxShadow> get nav => const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 16,
          offset: Offset(0, -4),
        ),
      ];
}
