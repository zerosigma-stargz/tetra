import 'package:flutter/material.dart';

import 'package:tetra/domain/models/active_piece.dart';
import 'package:tetra/domain/models/tetromino_shape.dart';
import 'package:tetra/ui/core/theme/tetra_colors.dart';
import 'package:tetra/ui/core/theme/tetra_typography.dart';

/// Compact `BERIKUT` next-piece card adapting cleanly between 4x4 and 5x5 shapes.
class NextPiecePreview extends StatelessWidget {
  const NextPiecePreview({
    super.key,
    required this.nextPiece,
  });

  final QueuedPiece nextPiece;

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    final shape = TetrominoShape.of(nextPiece.type);
    final cells = shape.cellsForRotation(0);

    final gridCols = shape.boxSize >= 5 ? 5 : 4;
    final gridRows = shape.boxSize >= 5 ? 3 : 3;

    var minRow = shape.boxSize;
    var maxRow = 0;
    var minCol = shape.boxSize;
    var maxCol = 0;
    for (final c in cells) {
      if (c.row < minRow) minRow = c.row;
      if (c.row > maxRow) maxRow = c.row;
      if (c.col < minCol) minCol = c.col;
      if (c.col > maxCol) maxCol = c.col;
    }

    final pieceHeight = (maxRow - minRow) + 1;
    final pieceWidth = (maxCol - minCol) + 1;
    final rowOffset = ((gridRows - pieceHeight) ~/ 2) - minRow;
    final colOffset = ((gridCols - pieceWidth) ~/ 2) - minCol;

    final occupied = <String>{
      for (final c in cells) '${c.row + rowOffset}:${c.col + colOffset}',
    };
    final pieceColor = colors.colorForBlock(nextPiece.type);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant, width: 1),
      ),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'BERIKUT',
              style: TetraTypography.labelSm(colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 68,
            decoration: BoxDecoration(
              color: colors.outlineVariant,
              border: Border.all(color: colors.outlineVariant, width: 1),
            ),
            child: AspectRatio(
              aspectRatio: gridCols / gridRows,
              child: Column(
                children: List<Widget>.generate(gridRows, (r) {
                  return Expanded(
                    child: Row(
                      children: List<Widget>.generate(gridCols, (c) {
                        final filled = occupied.contains('$r:$c');
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.only(
                              right: c < gridCols - 1 ? 1 : 0,
                              bottom: r < gridRows - 1 ? 1 : 0,
                            ),
                            decoration: BoxDecoration(
                              color: filled ? pieceColor : colors.surface,
                              borderRadius: filled
                                  ? BorderRadius.circular(2)
                                  : BorderRadius.zero,
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),
            ),
          ),
          if (nextPiece.isFastSpawn || !nextPiece.type.isClassic) ...<Widget>[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: nextPiece.isFastSpawn
                    ? colors.accent
                    : colors.surfaceContainer,
                borderRadius: BorderRadius.circular(2),
                border: nextPiece.isFastSpawn
                    ? null
                    : Border.all(color: colors.outlineVariant, width: 1),
              ),
              child: Text(
                nextPiece.isFastSpawn ? 'CEPAT' : nextPiece.type.label.toUpperCase(),
                style: TetraTypography.labelSm(
                  nextPiece.isFastSpawn
                      ? colors.onAccent
                      : colors.primary,
                ).copyWith(fontSize: 9.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
