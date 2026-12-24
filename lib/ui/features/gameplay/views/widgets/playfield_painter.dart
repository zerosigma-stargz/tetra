import 'package:flutter/material.dart';

import 'package:tetra/domain/models/game_state.dart';
import 'package:tetra/ui/core/theme/tetra_colors.dart';

/// High-FPS tactile Swiss-grid playfield renderer (10x20 matrix).
class PlayfieldPainter extends CustomPainter {
  PlayfieldPainter({
    required this.state,
    required this.colors,
  });

  final GameState state;
  final TetraColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = state.board.length;
    final cols = state.board.first.length;
    const gap = 1.0;

    final cellW = (size.width - (gap * (cols + 1))) / cols;
    final cellH = (size.height - (gap * (rows + 1))) / rows;

    // 1. Hairline grid background (acts as crisp 1px seam between all cells)
    final gridBgPaint = Paint()..color = colors.outlineVariant;
    canvas.drawRect(Offset.zero & size, gridBgPaint);

    final emptyCellPaint = Paint()..color = colors.surface;
    final clearingRowsSet = state.clearingRows.toSet();
    final clearFlashPaint = Paint()..color = colors.accent;

    // 2. Empty cells & locked blocks
    for (var r = 0; r < rows; r++) {
      final top = gap + r * (cellH + gap);
      final isClearing = clearingRowsSet.contains(r);

      for (var c = 0; c < cols; c++) {
        final left = gap + c * (cellW + gap);
        final rect = Rect.fromLTWH(left, top, cellW, cellH);

        if (isClearing) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)),
            clearFlashPaint,
          );
          continue;
        }

        final lockedType = state.board[r][c];
        if (lockedType == null) {
          canvas.drawRect(rect, emptyCellPaint);
        } else {
          _drawBlockCell(canvas, rect, colors.colorForBlock(lockedType));
        }
      }
    }

    // 3. Ghost landing projection (25% opacity matching GameplayScreen.html)
    final active = state.activePiece;
    final ghostRow = state.ghostRow;
    if (active != null && ghostRow != null && ghostRow != active.row) {
      final ghostColor = colors.colorForBlock(active.type);
      final ghostFill = Paint()..color = ghostColor.withValues(alpha: 0.24);
      final ghostStroke = Paint()
        ..color = ghostColor.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;

      final localCells = active.shape.cellsForRotation(active.rotation);
      for (final offset in localCells) {
        final r = ghostRow + offset.row;
        final c = active.col + offset.col;
        if (r < 0 || r >= rows || c < 0 || c >= cols) continue;
        final rect = Rect.fromLTWH(
          gap + c * (cellW + gap),
          gap + r * (cellH + gap),
          cellW,
          cellH,
        );
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(2));
        canvas.drawRRect(rrect, ghostFill);
        canvas.drawRRect(rrect.deflate(0.5), ghostStroke);
      }
    }

    // 4. Active falling piece
    if (active != null) {
      final activeColor = colors.colorForBlock(active.type);
      for (final cell in active.absoluteCells) {
        if (cell.row < 0 || cell.row >= rows || cell.col < 0 || cell.col >= cols) {
          continue;
        }
        final rect = Rect.fromLTWH(
          gap + cell.col * (cellW + gap),
          gap + cell.row * (cellH + gap),
          cellW,
          cellH,
        );
        _drawBlockCell(
          canvas,
          rect,
          activeColor,
          highlightAccent: active.isFastSpawn,
        );
      }
    }
  }

  void _drawBlockCell(
    Canvas canvas,
    Rect rect,
    Color baseColor, {
    bool highlightAccent = false,
  }) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(2));
    canvas.drawRRect(rrect, Paint()..color = baseColor);

    // Subtle crisp top-edge geometric highlight (flat tactile arcade polish, zero blur)
    final highlightHeight = (rect.height * 0.18).clamp(1.5, 3.0);
    final highlightRect = Rect.fromLTWH(
      rect.left + 1,
      rect.top + 1,
      rect.width - 2,
      highlightHeight,
    );
    canvas.drawRect(
      highlightRect,
      Paint()
        ..color = highlightAccent
            ? colors.accent.withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.24),
    );
  }

  @override
  bool shouldRepaint(PlayfieldPainter oldDelegate) {
    return oldDelegate.state != state || oldDelegate.colors != colors;
  }
}
