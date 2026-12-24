import 'block_type.dart';

/// Grid coordinate relative to a piece's top-left bounding box origin.
class CellOffset {
  const CellOffset(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CellOffset && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'CellOffset($row, $col)';
}

/// Geometry and precomputed 4-state clockwise rotations for every [BlockType].
class TetrominoShape {
  const TetrominoShape({
    required this.type,
    required this.boxSize,
    required this.rotations,
  });

  final BlockType type;
  final int boxSize;
  final List<List<CellOffset>> rotations;

  List<CellOffset> cellsForRotation(int rotation) {
    final normalized = ((rotation % 4) + 4) % 4;
    return rotations[normalized];
  }

  static final Map<BlockType, TetrominoShape> _catalog =
      Map<BlockType, TetrominoShape>.unmodifiable({
    // Classic 7 Tetrominoes
    BlockType.i: _build(
      BlockType.i,
      4,
      const [
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(1, 2),
        CellOffset(1, 3),
      ],
    ),
    BlockType.o: _buildFixed(
      BlockType.o,
      2,
      const [
        CellOffset(0, 0),
        CellOffset(0, 1),
        CellOffset(1, 0),
        CellOffset(1, 1),
      ],
    ),
    BlockType.t: _build(
      BlockType.t,
      3,
      const [
        CellOffset(0, 1),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(1, 2),
      ],
    ),
    BlockType.s: _build(
      BlockType.s,
      3,
      const [
        CellOffset(0, 1),
        CellOffset(0, 2),
        CellOffset(1, 0),
        CellOffset(1, 1),
      ],
    ),
    BlockType.z: _build(
      BlockType.z,
      3,
      const [
        CellOffset(0, 0),
        CellOffset(0, 1),
        CellOffset(1, 1),
        CellOffset(1, 2),
      ],
    ),
    BlockType.j: _build(
      BlockType.j,
      3,
      const [
        CellOffset(0, 0),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(1, 2),
      ],
    ),
    BlockType.l: _build(
      BlockType.l,
      3,
      const [
        CellOffset(0, 2),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(1, 2),
      ],
    ),

    // Tier 2 — VARIASI (Level 3+)
    BlockType.miniL: _build(
      BlockType.miniL,
      2,
      const [
        CellOffset(0, 0),
        CellOffset(1, 0),
        CellOffset(1, 1),
      ],
    ),
    BlockType.uCup: _build(
      BlockType.uCup,
      3,
      const [
        CellOffset(0, 0),
        CellOffset(0, 2),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(1, 2),
      ],
    ),
    BlockType.pBlock: _build(
      BlockType.pBlock,
      3,
      const [
        CellOffset(0, 0),
        CellOffset(0, 1),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(2, 0),
      ],
    ),

    // Tier 3 — KOMPLEKS (Level 5+)
    BlockType.plus: _buildFixed(
      BlockType.plus,
      3,
      const [
        CellOffset(0, 1),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(1, 2),
        CellOffset(2, 1),
      ],
    ),
    BlockType.wStairs: _build(
      BlockType.wStairs,
      3,
      const [
        CellOffset(0, 0),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(2, 1),
        CellOffset(2, 2),
      ],
    ),
    BlockType.fTwist: _build(
      BlockType.fTwist,
      3,
      const [
        CellOffset(0, 1),
        CellOffset(0, 2),
        CellOffset(1, 0),
        CellOffset(1, 1),
        CellOffset(2, 1),
      ],
    ),

    // Tier 4 — MASTER (Level 7+)
    BlockType.longI: _build(
      BlockType.longI,
      5,
      const [
        CellOffset(2, 0),
        CellOffset(2, 1),
        CellOffset(2, 2),
        CellOffset(2, 3),
        CellOffset(2, 4),
      ],
    ),
    BlockType.bigT: _build(
      BlockType.bigT,
      3,
      const [
        CellOffset(0, 0),
        CellOffset(0, 1),
        CellOffset(0, 2),
        CellOffset(1, 1),
        CellOffset(2, 1),
      ],
    ),
  });

  static TetrominoShape of(BlockType type) => _catalog[type]!;

  static TetrominoShape _build(
    BlockType type,
    int boxSize,
    List<CellOffset> base,
  ) {
    final rot0 = List<CellOffset>.unmodifiable(base);
    final rot1 = _rotateClockwise(rot0, boxSize);
    final rot2 = _rotateClockwise(rot1, boxSize);
    final rot3 = _rotateClockwise(rot2, boxSize);
    return TetrominoShape(
      type: type,
      boxSize: boxSize,
      rotations: List<List<CellOffset>>.unmodifiable([rot0, rot1, rot2, rot3]),
    );
  }

  static TetrominoShape _buildFixed(
    BlockType type,
    int boxSize,
    List<CellOffset> base,
  ) {
    final fixed = List<CellOffset>.unmodifiable(base);
    return TetrominoShape(
      type: type,
      boxSize: boxSize,
      rotations: List<List<CellOffset>>.unmodifiable([fixed, fixed, fixed, fixed]),
    );
  }

  static List<CellOffset> _rotateClockwise(
    List<CellOffset> cells,
    int boxSize,
  ) {
    return List<CellOffset>.unmodifiable(
      cells.map((c) => CellOffset(c.col, boxSize - 1 - c.row)),
    );
  }
}
