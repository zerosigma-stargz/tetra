import 'block_type.dart';
import 'tetromino_shape.dart';

/// A piece queued to spawn next, including its per-spawn speed variation.
class QueuedPiece {
  const QueuedPiece({
    required this.type,
    required this.speedFactor,
    required this.isFastSpawn,
  });

  final BlockType type;

  /// Multiplier applied to the level's base gravity interval.
  /// `< 1.0` means faster drop speed; `> 1.0` means slightly slower.
  final double speedFactor;

  /// True when this piece spawns with a noticeably accelerated tempo.
  final bool isFastSpawn;
}

/// Immutable active falling piece on the 10x20 TETRA board.
class ActivePiece {
  const ActivePiece({
    required this.type,
    required this.rotation,
    required this.row,
    required this.col,
    required this.speedFactor,
    required this.isFastSpawn,
  });

  final BlockType type;
  final int rotation;
  final int row;
  final int col;
  final double speedFactor;
  final bool isFastSpawn;

  TetrominoShape get shape => TetrominoShape.of(type);

  List<CellOffset> get absoluteCells {
    final local = shape.cellsForRotation(rotation);
    return local
        .map((offset) => CellOffset(row + offset.row, col + offset.col))
        .toList(growable: false);
  }

  ActivePiece copyWith({
    BlockType? type,
    int? rotation,
    int? row,
    int? col,
    double? speedFactor,
    bool? isFastSpawn,
  }) {
    return ActivePiece(
      type: type ?? this.type,
      rotation: rotation ?? this.rotation,
      row: row ?? this.row,
      col: col ?? this.col,
      speedFactor: speedFactor ?? this.speedFactor,
      isFastSpawn: isFastSpawn ?? this.isFastSpawn,
    );
  }
}
