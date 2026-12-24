import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Three-voice TETRA typography matching `DESIGN.md`:
/// - Silkscreen (`display*`, `headline*`)
/// - Space Grotesk (`title*`, `body*`)
/// - IBM Plex Mono (`score*`, `label*`) with tabular numerals.
class TetraTypography {
  const TetraTypography._();

  static TextStyle displayLgMobile(Color color) => GoogleFonts.silkscreen(
        fontSize: 30,
        height: 36 / 30,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle headlineLgMobile(Color color) => GoogleFonts.silkscreen(
        fontSize: 22,
        height: 28 / 22,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle scoreHero(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 32,
        height: 36 / 32,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w700,
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  static TextStyle scoreXlMobile(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 28,
        height: 32 / 28,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w700,
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  static TextStyle scoreLg(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 20,
        height: 26 / 20,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w700,
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  static TextStyle scoreMd(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: 0,
        fontWeight: FontWeight.w700,
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  static TextStyle scoreSm(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
        color: color,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      );

  static TextStyle titleMd(Color color) => GoogleFonts.spaceGrotesk(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyMd(Color color) => GoogleFonts.spaceGrotesk(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle labelLg(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 13,
        height: 18 / 13,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle labelMd(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.5,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelSm(Color color) => GoogleFonts.ibmPlexMono(
        fontSize: 11.5,
        height: 14 / 11.5,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w500,
        color: color,
      );
}
