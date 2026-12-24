import 'package:flutter/material.dart';

import '../theme/tetra_colors.dart';
import '../theme/tetra_theme.dart';
import '../theme/tetra_typography.dart';

/// Header theme toggle pill (`TERANG` / `GELAP`) shared across all screens.
class ThemeTogglePill extends StatelessWidget {
  const ThemeTogglePill({
    super.key,
    required this.themeController,
  });

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final isDark = themeController.isDarkMode;
        return Semantics(
          button: true,
          toggled: isDark,
          label: 'Ganti mode terang atau gelap',
          child: InkWell(
            key: const Key('theme_toggle_pill'),
            onTap: themeController.toggle,
            borderRadius: BorderRadius.circular(9999),
            child: AnimatedContainer(
              duration: TetraTheme.themeSwitchDuration,
              curve: TetraTheme.themeSwitchCurve,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: colors.outlineVariant, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                    size: 16,
                    color: colors.onSurface,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isDark ? 'GELAP' : 'TERANG',
                    style: TetraTypography.labelSm(colors.onSurface),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
