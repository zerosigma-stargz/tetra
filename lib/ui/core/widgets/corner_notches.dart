import 'package:flutter/material.dart';

import '../theme/tetra_colors.dart';

/// Crisp 12x12 grid-snapped 45-degree corner notches from DESIGN.md.
class CornerNotches extends StatelessWidget {
  const CornerNotches({
    super.key,
    required this.child,
    this.size = 12,
  });

  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    return Stack(
      children: <Widget>[
        child,
        Positioned(
          top: 0,
          left: 0,
          child: IgnorePointer(
            child: CustomPaint(
              size: Size.square(size),
              painter: _CornerTrianglePainter(
                color: colors.onSurface,
                isRight: false,
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IgnorePointer(
            child: CustomPaint(
              size: Size.square(size),
              painter: _CornerTrianglePainter(
                color: colors.onSurface,
                isRight: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CornerTrianglePainter extends CustomPainter {
  const _CornerTrianglePainter({
    required this.color,
    required this.isRight,
  });

  final Color color;
  final bool isRight;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    if (isRight) {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..close();
    } else {
      path
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(0, size.height)
        ..close();
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornerTrianglePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isRight != isRight;
}
