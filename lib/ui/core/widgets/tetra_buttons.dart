import 'package:flutter/material.dart';

import '../theme/tetra_colors.dart';
import '../theme/tetra_theme.dart';
import '../theme/tetra_typography.dart';

/// Responsive Swiss-grid mobile shell constrained to maxWidth 448 with 1px side borders.
class TetraShell extends StatelessWidget {
  const TetraShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.symmetric(
                  vertical: BorderSide(color: colors.outlineVariant, width: 1),
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary tactile CTA button with 100ms mechanical press feedback.
class TetraPrimaryButton extends StatefulWidget {
  const TetraPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  State<TetraPrimaryButton> createState() => _TetraPrimaryButtonState();
}

class _TetraPrimaryButtonState extends State<TetraPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedSlide(
        duration: TetraTheme.stateChangeDuration,
        curve: Curves.easeOut,
        offset: _pressed ? const Offset(0, 0.04) : Offset.zero,
        child: Material(
          color: colors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: BorderSide(color: colors.primary, width: 1),
          ),
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (widget.icon != null) ...<Widget>[
                      Icon(widget.icon, size: 20, color: colors.onPrimary),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      widget.label.toUpperCase(),
                      style: TetraTypography.labelLg(colors.onPrimary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary hairline-outlined button matching `button-secondary`.
class TetraSecondaryButton extends StatelessWidget {
  const TetraSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(color: colors.outlineVariant, width: 1),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
            child: Center(
              child: Text(
                label.toUpperCase(),
                style: TetraTypography.labelLg(colors.onSurface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact 36x36 hairline icon button matching `button-icon`.
class TetraIconButton extends StatelessWidget {
  const TetraIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: BorderSide(color: colors.outlineVariant, width: 1),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            width: 36,
            height: 36,
            child: Center(
              child: Icon(icon, size: 18, color: colors.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}
