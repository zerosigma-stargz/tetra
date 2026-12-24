import 'package:flutter/material.dart';

import 'package:tetra/domain/models/block_type.dart';
import 'package:tetra/ui/core/theme/tetra_colors.dart';
import 'package:tetra/ui/core/theme/tetra_typography.dart';

/// Tactile 10x5 geometric preview matrix from `TitleScreen.html`.
///
/// Defaults to the classic 7-tetromino layout; tapping cycles through
/// progressive shape tiers (Klasik -> Variasi -> Kompleks) to preview
/// how shapes evolve as level increases.
class PreviewMatrixCard extends StatefulWidget {
  const PreviewMatrixCard({super.key});

  @override
  State<PreviewMatrixCard> createState() => _PreviewMatrixCardState();
}

class _PreviewMatrixCardState extends State<PreviewMatrixCard> {
  int _presetIndex = 0;

  static const List<_PreviewPreset> _presets = <_PreviewPreset>[
    _PreviewPreset(
      badge: '7 TETROMINO',
      rows: <String>[
        '..T...IIII',
        '.TTT.OO..L',
        'ZZ...OOLLL',
        '.ZZSSJ....',
        'JJSSJJJOO.',
      ],
    ),
    _PreviewPreset(
      badge: 'LV 3+ VARIASI',
      rows: <String>[
        'U.U..PP..M',
        'UUU..PP.MM',
        '..T..P....',
        '.TTT.IIII.',
        'ZZ...OOLLL',
      ],
    ),
    _PreviewPreset(
      badge: 'LV 5+ PENTOMINO',
      rows: <String>[
        '.+..W...FF',
        '+++.WW.FF.',
        '.+...WW.F.',
        'BBBBB..TTT',
        'U.U.JJJ.T.',
      ],
    ),
  ];

  void _cyclePreset() {
    setState(() {
      _presetIndex = (_presetIndex + 1) % _presets.length;
    });
  }

  BlockType? _parseChar(String ch) {
    return switch (ch) {
      'I' => BlockType.i,
      'O' => BlockType.o,
      'T' => BlockType.t,
      'S' => BlockType.s,
      'Z' => BlockType.z,
      'J' => BlockType.j,
      'L' => BlockType.l,
      'M' => BlockType.miniL,
      'U' => BlockType.uCup,
      'P' => BlockType.pBlock,
      '+' => BlockType.plus,
      'W' => BlockType.wStairs,
      'F' => BlockType.fTwist,
      'B' => BlockType.longI,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = TetraColors.of(context);
    final preset = _presets[_presetIndex];

    return GestureDetector(
      key: const Key('preview_matrix_card'),
      onTap: _cyclePreset,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border.all(color: colors.outlineVariant, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'PAPAN PRATINJAU',
                      style: TetraTypography.labelSm(colors.onSurfaceVariant),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      preset.badge,
                      style: TetraTypography.labelSm(colors.primary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                border: Border.all(color: colors.outlineVariant, width: 1),
              ),
              child: AspectRatio(
                aspectRatio: 10 / 5,
                child: Column(
                  children: List<Widget>.generate(5, (r) {
                    return Expanded(
                      child: Row(
                        children: List<Widget>.generate(10, (c) {
                          final type = _parseChar(preset.rows[r][c]);
                          return Expanded(
                            child: Container(
                              margin: EdgeInsets.only(
                                right: c < 9 ? 1 : 0,
                                bottom: r < 4 ? 1 : 0,
                              ),
                              decoration: BoxDecoration(
                                color: type != null
                                    ? colors.colorForBlock(type)
                                    : colors.surface,
                                borderRadius: type != null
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
          ],
        ),
      ),
    );
  }
}

class _PreviewPreset {
  const _PreviewPreset({
    required this.badge,
    required this.rows,
  });

  final String badge;
  final List<String> rows;
}
