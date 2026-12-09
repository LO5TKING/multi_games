import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:multi_game/features/game_2048/logic/game_2048_engine.dart';
import 'package:multi_game/features/game_2048/models/move_direction.dart';

void main() {
  group('Game2048Engine', () {
    test('createInitialBoard spawns exactly two non-zero tiles', () {
      final board = Game2048Engine.createInitialBoard(Random(42));
      expect(board.length, 16);
      final nonZero = board.where((v) => v != 0).toList();
      expect(nonZero.length, 2);
      expect(nonZero.every((v) => v == 2 || v == 4), isTrue);
    });

    test('single merge per move: [2, 2, 4, 0] left becomes [4, 4, 0, 0]', () {
      const board = [
        2, 2, 4, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
      ];

      final result = Game2048Engine.move(board, MoveDirection.left);
      expect(result.moved, isTrue);
      expect(result.scoreGained, 4);
      expect(result.board.sublist(0, 4), [4, 4, 0, 0]);
      expect(result.mergedIndices, {0});
    });

    test('double pair merge: [2, 2, 2, 2] left becomes [4, 4, 0, 0]', () {
      const board = [
        2, 2, 2, 2,
        0, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
      ];

      final result = Game2048Engine.move(board, MoveDirection.left);
      expect(result.moved, isTrue);
      expect(result.scoreGained, 8);
      expect(result.board.sublist(0, 4), [4, 4, 0, 0]);
      expect(result.mergedIndices, {0, 1});
    });

    test('move right, up, and down slide and merge correctly', () {
      const board = [
        2, 0, 2, 4,
        2, 0, 0, 0,
        4, 0, 0, 0,
        0, 0, 0, 0,
      ];

      final right = Game2048Engine.move(board, MoveDirection.right);
      expect(right.board.sublist(0, 4), [0, 0, 4, 4]);
      expect(right.scoreGained, 4);

      final up = Game2048Engine.move(board, MoveDirection.up);
      // Column 0: [2, 2, 4, 0] -> [4, 4, 0, 0]
      expect([up.board[0], up.board[4], up.board[8], up.board[12]], [4, 4, 0, 0]);
      expect(up.scoreGained, 4);

      final down = Game2048Engine.move(board, MoveDirection.down);
      // Column 0: [2, 2, 4, 0] -> [0, 0, 4, 4]
      expect(
        [down.board[0], down.board[4], down.board[8], down.board[12]],
        [0, 0, 4, 4],
      );
      expect(down.scoreGained, 4);
    });

    test('move returns moved=false when no tile can slide or merge', () {
      const board = [
        2, 4, 8, 16,
        0, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
      ];

      final result = Game2048Engine.move(board, MoveDirection.up);
      expect(result.moved, isFalse);
      expect(result.scoreGained, 0);
      expect(result.board, board);
    });

    test('canMove is false only when full with no adjacent equal tiles', () {
      const gameOverBoard = [
        2, 4, 2, 4,
        4, 2, 4, 2,
        2, 4, 2, 4,
        4, 2, 4, 2,
      ];
      expect(Game2048Engine.canMove(gameOverBoard), isFalse);

      const mergeableBoard = [
        2, 4, 2, 4,
        4, 2, 4, 2,
        2, 4, 2, 4,
        4, 2, 4, 4,
      ];
      expect(Game2048Engine.canMove(mergeableBoard), isTrue);
    });

    test('hasReached2048 detects 2048 tile', () {
      const winningBoard = [
        2, 4, 8, 16,
        32, 64, 128, 256,
        512, 1024, 2048, 0,
        0, 0, 0, 0,
      ];
      expect(Game2048Engine.hasReached2048(winningBoard), isTrue);
    });
  });
}
