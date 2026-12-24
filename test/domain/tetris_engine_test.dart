import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:tetra/domain/engine/tetris_engine.dart';
import 'package:tetra/domain/models/active_piece.dart';
import 'package:tetra/domain/models/block_type.dart';
import 'package:tetra/domain/models/game_state.dart';

void main() {
  group('TetrisEngine', () {
    test('starts cleanly with active piece, ghost row, and next piece', () {
      final engine = TetrisEngine(random: math.Random(1));
      engine.startNewGame();

      final state = engine.state;
      expect(state.status, GameStatus.playing);
      expect(state.activePiece, isNotNull);
      expect(state.ghostRow, isNotNull);
      expect(state.ghostRow!, greaterThan(state.activePiece!.row));
      expect(state.score, 0);
      expect(state.level, 1);
      expect(state.lines, 0);
    });

    test('clamps horizontal movement within 10-column bounds', () {
      final engine = TetrisEngine(random: math.Random(2));
      engine.startNewGame();

      for (var i = 0; i < 15; i++) {
        engine.moveLeft();
      }
      final leftCells = engine.state.activePiece!.absoluteCells;
      expect(leftCells.every((c) => c.col >= 0), isTrue);

      for (var i = 0; i < 20; i++) {
        engine.moveRight();
      }
      final rightCells = engine.state.activePiece!.absoluteCells;
      expect(rightCells.every((c) => c.col < 10), isTrue);
    });

    test('rotates with wall-kicks near left and right walls without going out of bounds', () {
      final engine = TetrisEngine(random: math.Random(3));
      engine.startNewGame(startingLevel: 7);

      // Push flush to left wall and rotate 4 times
      for (var i = 0; i < 12; i++) {
        engine.moveLeft();
      }
      for (var r = 0; r < 4; r++) {
        engine.rotateClockwise();
        final cells = engine.state.activePiece!.absoluteCells;
        expect(cells.every((c) => c.col >= 0 && c.col < 10), isTrue);
      }

      // Push flush to right wall and rotate 4 times
      for (var i = 0; i < 15; i++) {
        engine.moveRight();
      }
      for (var r = 0; r < 4; r++) {
        engine.rotateClockwise();
        final cells = engine.state.activePiece!.absoluteCells;
        expect(cells.every((c) => c.col >= 0 && c.col < 10), isTrue);
      }
    });

    test('soft drop and hard drop award points and transition through spawn delay', () {
      final engine = TetrisEngine(random: math.Random(5));
      engine.startNewGame();

      final moved = engine.softDropStep();
      expect(moved, isTrue);
      expect(engine.state.score, 1);

      final beforeHardDrop = engine.state.score;
      final dropDistance = engine.hardDrop();
      expect(dropDistance, greaterThan(0));
      expect(engine.state.score, beforeHardDrop + (dropDistance * 2));
      expect(engine.state.status, GameStatus.spawning);

      // Tick past spawn delay -> next piece spawns
      for (var i = 0; i < 10; i++) {
        engine.tick(50);
      }
      expect(engine.state.status, GameStatus.playing);
      expect(engine.state.piecesSpawned, 2);
    });

    test('pause completely freezes gravity and spawn timers until resumed', () {
      final engine = TetrisEngine(random: math.Random(8));
      engine.startNewGame();
      final initialRow = engine.state.activePiece!.row;

      engine.pause();
      expect(engine.state.isPaused, isTrue);
      for (var i = 0; i < 30; i++) {
        engine.tick(100);
      }
      expect(engine.state.activePiece!.row, initialRow);

      engine.resume();
      expect(engine.state.status, GameStatus.playing);
      for (var i = 0; i < 15; i++) {
        engine.tick(100);
      }
      expect(engine.state.activePiece!.row, greaterThan(initialRow));
    });

    test('stacking pieces to the top triggers GameStatus.gameOver', () {
      final engine = TetrisEngine(random: math.Random(11));
      engine.startNewGame();

      var guard = 0;
      while (!engine.state.isGameOver && guard < 120) {
        if (engine.state.status == GameStatus.playing) {
          engine.hardDrop();
        } else {
          engine.tick(100);
        }
        guard++;
      }

      expect(engine.state.isGameOver, isTrue);
      expect(engine.drainEvents(), contains(EngineEvent.gameOver));
    });

    test('clears completed lines, awards score, and levels up into VARIASI tier', () {
      final engine = TetrisEngine(random: math.Random(15));
      engine.startNewGame();

      // Prepare bottom row missing only columns 6..9 so horizontal I-piece clears it
      final board = List<List<BlockType?>>.generate(
        20,
        (r) => List<BlockType?>.generate(
          10,
          (c) => (r == 19 && c < 6) ? BlockType.j : null,
        ),
      );

      // Seed at Level 2 with 15 lines cleared -> clearing 1 line reaches 16 lines (Level 3 / VARIASI!)
      engine.seedForTesting(
        board: board,
        activePiece: const ActivePiece(
          type: BlockType.i,
          rotation: 0,
          row: 17,
          col: 6,
          speedFactor: 1.0,
          isFastSpawn: false,
        ),
        level: 2,
        lines: 15,
        score: 1000,
      );

      engine.hardDrop();
      expect(engine.state.status, GameStatus.clearing);
      expect(engine.state.clearingRows, <int>[19]);

      // Advance past clear flash (150ms)
      engine.tick(100);
      engine.tick(100);

      expect(engine.state.lines, 16);
      expect(engine.state.level, 3);
      expect(engine.state.difficulty.tierLabel, 'VARIASI');
      expect(engine.state.difficulty.hasExtendedShapes, isTrue);
      expect(engine.state.difficulty.hasDynamicSpawnSpeed, isTrue);
      expect(engine.state.levelBanner, 'LEVEL 03 • VARIASI');
      expect(engine.state.score, greaterThan(1000));
      expect(engine.drainEvents(), contains(EngineEvent.levelUp));
    });
  });
}
