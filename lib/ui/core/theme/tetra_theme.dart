import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/repositories/game_repository.dart';
import 'tetra_colors.dart';

/// Builds Material [ThemeData] backed by [TetraColors] for Light & Dark modes.
class TetraTheme {
  const TetraTheme._();

  static const Duration themeSwitchDuration = Duration(milliseconds: 180);
  static const Curve themeSwitchCurve = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Duration stateChangeDuration = Duration(milliseconds: 100);

  static ThemeData light() => _build(Brightness.light, TetraColors.light);
  static ThemeData dark() => _build(Brightness.dark, TetraColors.dark);

  static ThemeData _build(Brightness brightness, TetraColors palette) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.surface,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        primaryContainer: palette.primaryContainer,
        onPrimaryContainer: palette.onPrimaryContainer,
        secondary: palette.primary,
        onSecondary: palette.onPrimary,
        error: palette.error,
        onError: isDark ? const Color(0xFF690005) : Colors.white,
        surface: palette.surface,
        onSurface: palette.onSurface,
        outline: palette.outline,
        outlineVariant: palette.outlineVariant,
      ),
      dividerColor: palette.outlineVariant,
      splashFactory: InkRipple.splashFactory,
      extensions: <ThemeExtension<dynamic>>[palette],
    );
  }
}

/// Synchronized Light/Dark theme controller persisted via [GameRepository].
class ThemeController extends ChangeNotifier {
  ThemeController({required GameRepository repository})
      : _repository = repository,
        _isDarkMode = repository.loadIsDarkMode() {
    _applySystemUiOverlay();
  }

  final GameRepository _repository;
  bool _isDarkMode;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> toggle() => setDarkMode(!_isDarkMode);

  Future<void> setDarkMode(bool isDark) async {
    if (_isDarkMode == isDark) return;
    _isDarkMode = isDark;
    _applySystemUiOverlay();
    notifyListeners();
    await _repository.saveIsDarkMode(isDark);
  }

  void _applySystemUiOverlay() {
    final palette = _isDarkMode ? TetraColors.dark : TetraColors.light;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            _isDarkMode ? Brightness.light : Brightness.dark,
        statusBarBrightness: _isDarkMode ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: palette.surfaceContainerLow,
        systemNavigationBarIconBrightness:
            _isDarkMode ? Brightness.light : Brightness.dark,
      ),
    );
  }
}
