import 'package:flutter/material.dart';

import '../../../domain/models/block_type.dart';

/// Exact TETRA color tokens mapped from `DESIGN.md` & `tailwind.config.js`.
@immutable
class TetraColors extends ThemeExtension<TetraColors> {
  const TetraColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.error,
    required this.tetroI,
    required this.tetroO,
    required this.tetroT,
    required this.tetroS,
    required this.tetroZ,
    required this.tetroJ,
    required this.tetroL,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color surface;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color warning;
  final Color error;

  // Classic 7 tetromino tokens
  final Color tetroI;
  final Color tetroO;
  final Color tetroT;
  final Color tetroS;
  final Color tetroZ;
  final Color tetroJ;
  final Color tetroL;

  static const TetraColors light = TetraColors(
    primary: Color(0xFF004AC6),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF2563EB),
    onPrimaryContainer: Color(0xFFEEEFFF),
    surface: Color(0xFFFBF8FC),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF6F2F7),
    surfaceContainer: Color(0xFFF0EDF1),
    surfaceContainerHigh: Color(0xFFEAE7EB),
    surfaceContainerHighest: Color(0xFFE4E1E6),
    onSurface: Color(0xFF1B1B1E),
    onSurfaceVariant: Color(0xFF434655),
    outline: Color(0xFF737686),
    outlineVariant: Color(0xFFC3C6D7),
    accent: Color(0xFFF5C900),
    onAccent: Color(0xFF18181B),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    error: Color(0xFFBA1A1A),
    tetroI: Color(0xFF06B6D4),
    tetroO: Color(0xFFEAB308),
    tetroT: Color(0xFF9333EA),
    tetroS: Color(0xFF22C55E),
    tetroZ: Color(0xFFEF4444),
    tetroJ: Color(0xFF2563EB),
    tetroL: Color(0xFFF97316),
  );

  static const TetraColors dark = TetraColors(
    primary: Color(0xFFB4C5FF),
    onPrimary: Color(0xFF002A78),
    primaryContainer: Color(0xFF2563EB),
    onPrimaryContainer: Color(0xFFEEEFFF),
    surface: Color(0xFF131316),
    surfaceContainerLowest: Color(0xFF0E0E11),
    surfaceContainerLow: Color(0xFF1B1B1E),
    surfaceContainer: Color(0xFF1F1F22),
    surfaceContainerHigh: Color(0xFF2A2A2D),
    surfaceContainerHighest: Color(0xFF353438),
    onSurface: Color(0xFFE4E1E6),
    onSurfaceVariant: Color(0xFFC3C6D7),
    outline: Color(0xFF8D90A0),
    outlineVariant: Color(0xFF434655),
    accent: Color(0xFFF5C900),
    onAccent: Color(0xFF18181B),
    success: Color(0xFF15803D),
    warning: Color(0xFFB45309),
    error: Color(0xFFFFB4AB),
    tetroI: Color(0xFF06B6D4),
    tetroO: Color(0xFFEAB308),
    tetroT: Color(0xFF9333EA),
    tetroS: Color(0xFF22C55E),
    tetroZ: Color(0xFFEF4444),
    tetroJ: Color(0xFF2563EB),
    tetroL: Color(0xFFF97316),
  );

  /// Distinct, mode-consistent tactile colors for classic & progressive pieces.
  Color colorForBlock(BlockType type) {
    return switch (type) {
      BlockType.i => tetroI,
      BlockType.o => tetroO,
      BlockType.t => tetroT,
      BlockType.s => tetroS,
      BlockType.z => tetroZ,
      BlockType.j => tetroJ,
      BlockType.l => tetroL,
      BlockType.miniL => const Color(0xFF14B8A6), // Teal
      BlockType.uCup => const Color(0xFFEC4899), // Rose Pink
      BlockType.pBlock => const Color(0xFF6366F1), // Indigo
      BlockType.plus => const Color(0xFFD946EF), // Fuchsia
      BlockType.wStairs => const Color(0xFF84CC16), // Lime
      BlockType.fTwist => const Color(0xFFF43F5E), // Crimson Coral
      BlockType.longI => const Color(0xFF0EA5E9), // Sky Cyan
      BlockType.bigT => const Color(0xFFF59E0B), // Amber Gold
    };
  }

  static TetraColors of(BuildContext context) {
    return Theme.of(context).extension<TetraColors>() ?? light;
  }

  @override
  TetraColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? surface,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    Color? accent,
    Color? onAccent,
    Color? success,
    Color? warning,
    Color? error,
    Color? tetroI,
    Color? tetroO,
    Color? tetroT,
    Color? tetroS,
    Color? tetroZ,
    Color? tetroJ,
    Color? tetroL,
  }) {
    return TetraColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      surface: surface ?? this.surface,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerHighest:
          surfaceContainerHighest ?? this.surfaceContainerHighest,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      tetroI: tetroI ?? this.tetroI,
      tetroO: tetroO ?? this.tetroO,
      tetroT: tetroT ?? this.tetroT,
      tetroS: tetroS ?? this.tetroS,
      tetroZ: tetroZ ?? this.tetroZ,
      tetroJ: tetroJ ?? this.tetroJ,
      tetroL: tetroL ?? this.tetroL,
    );
  }

  @override
  TetraColors lerp(ThemeExtension<TetraColors>? other, double t) {
    if (other is! TetraColors) return this;
    return TetraColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceContainerLowest:
          Color.lerp(surfaceContainerLowest, other.surfaceContainerLowest, t)!,
      surfaceContainerLow:
          Color.lerp(surfaceContainerLow, other.surfaceContainerLow, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      surfaceContainerHighest: Color.lerp(
          surfaceContainerHighest, other.surfaceContainerHighest, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      onSurfaceVariant:
          Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      outlineVariant: Color.lerp(outlineVariant, other.outlineVariant, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      tetroI: Color.lerp(tetroI, other.tetroI, t)!,
      tetroO: Color.lerp(tetroO, other.tetroO, t)!,
      tetroT: Color.lerp(tetroT, other.tetroT, t)!,
      tetroS: Color.lerp(tetroS, other.tetroS, t)!,
      tetroZ: Color.lerp(tetroZ, other.tetroZ, t)!,
      tetroJ: Color.lerp(tetroJ, other.tetroJ, t)!,
      tetroL: Color.lerp(tetroL, other.tetroL, t)!,
    );
  }
}
