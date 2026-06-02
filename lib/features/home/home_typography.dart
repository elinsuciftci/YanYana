import 'package:flutter/material.dart';
import 'package:yanyana_p/features/home/home_palette.dart';

/// Ana sayfa tipografi hiyerarşisi.
abstract final class HomeTypography {
  HomeTypography._();

  static const pageTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: HomePalette.textDark,
    height: 1.2,
    letterSpacing: -0.3,
  );

  static const sectionTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w800,
    color: HomePalette.textDark,
    height: 1.25,
    letterSpacing: -0.2,
  );

  static const sectionSubtitle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: HomePalette.textMuted,
    height: 1.35,
  );

  static const cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    color: HomePalette.textDark,
    height: 1.25,
  );

  static const cardSubtitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: HomePalette.textMuted,
    height: 1.35,
  );

  static const greetingTitle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: HomePalette.textDark,
    height: 1.2,
    letterSpacing: -0.4,
  );

  static const greetingBody = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: HomePalette.textMuted,
    height: 1.4,
  );

  static const tileTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: HomePalette.textDark,
    height: 1.2,
  );

  static const tileSubtitle = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: HomePalette.textMuted,
    height: 1.3,
  );

  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: HomePalette.textMuted,
    height: 1.3,
  );

  static const chipLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: HomePalette.textDark,
  );
}
