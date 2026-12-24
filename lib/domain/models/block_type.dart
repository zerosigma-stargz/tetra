/// All piece types available across progressive TETRA difficulty tiers.
enum BlockType {
  // Tier 1 — KLASIK (Level 1+): 7 classic tetrominoes
  i(label: 'I', unlockLevel: 1, isClassic: true),
  o(label: 'O', unlockLevel: 1, isClassic: true),
  t(label: 'T', unlockLevel: 1, isClassic: true),
  s(label: 'S', unlockLevel: 1, isClassic: true),
  z(label: 'Z', unlockLevel: 1, isClassic: true),
  j(label: 'J', unlockLevel: 1, isClassic: true),
  l(label: 'L', unlockLevel: 1, isClassic: true),

  // Tier 2 — VARIASI (Level 3+): compact corner & asymmetric 5-cell shapes
  miniL(label: 'Mini-L', unlockLevel: 3, isClassic: false),
  uCup(label: 'U-Cup', unlockLevel: 3, isClassic: false),
  pBlock(label: 'P-Block', unlockLevel: 4, isClassic: false),

  // Tier 3 — KOMPLEKS (Level 5+): challenging pentomino geometry
  plus(label: 'Plus', unlockLevel: 5, isClassic: false),
  wStairs(label: 'W-Stairs', unlockLevel: 5, isClassic: false),
  fTwist(label: 'F-Twist', unlockLevel: 6, isClassic: false),

  // Tier 4 — MASTER (Level 7+): high-complexity extended pieces
  longI(label: 'Long-I', unlockLevel: 7, isClassic: false),
  bigT(label: 'Big-T', unlockLevel: 7, isClassic: false);

  const BlockType({
    required this.label,
    required this.unlockLevel,
    required this.isClassic,
  });

  final String label;
  final int unlockLevel;
  final bool isClassic;

  static const List<BlockType> classicPieces = <BlockType>[
    BlockType.i,
    BlockType.o,
    BlockType.t,
    BlockType.s,
    BlockType.z,
    BlockType.j,
    BlockType.l,
  ];

  static List<BlockType> extendedPiecesForLevel(int level) {
    return BlockType.values
        .where((type) => !type.isClassic && type.unlockLevel <= level)
        .toList(growable: false);
  }
}
