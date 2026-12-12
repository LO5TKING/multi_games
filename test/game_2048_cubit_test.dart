import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/game_2048/cubit/game_2048_cubit.dart';
import 'package:multi_game/features/game_2048/models/move_direction.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Game2048Cubit', () {
    late HighScoreRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repository = HighScoreRepository(prefs);
    });

    test('loads initial bestScore from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({'high_score_game_2048': 512});
      final prefs = await SharedPreferences.getInstance();
      final repo = HighScoreRepository(prefs);

      final cubit = Game2048Cubit(
        highScoreRepository: repo,
        random: Random(1),
      );
      addTearDown(cubit.close);

      expect(cubit.state.bestScore, 512);
      expect(cubit.state.score, 0);
    });

    test('valid move updates score, spawns tile, and persists bestScore',
        () async {
      final cubit = Game2048Cubit(
        highScoreRepository: repository,
        random: Random(1),
        initialBoard: const [
          2, 2, 0, 0,
          0, 0, 0, 0,
          0, 0, 0, 0,
          0, 0, 0, 0,
        ],
      );
      addTearDown(cubit.close);

      await cubit.move(MoveDirection.left);

      expect(cubit.state.score, 4);
      expect(cubit.state.bestScore, 4);
      expect(repository.getHighScore(Game2048Cubit.gameId), 4);
      expect(cubit.state.board[0], 4);
      // Merged tile + 1 newly spawned tile = 2 non-zero cells.
      expect(cubit.state.board.where((v) => v != 0).length, 2);
    });

    test('invalid move does not spawn a tile', () async {
      const initial = [
        2, 4, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
      ];
      final cubit = Game2048Cubit(
        highScoreRepository: repository,
        random: Random(1),
        initialBoard: initial,
      );
      addTearDown(cubit.close);

      await cubit.move(MoveDirection.left);

      expect(cubit.state.board, initial);
      expect(cubit.state.score, 0);
    });

    test('reaching 2048 triggers win overlay and continueAfterWin dismisses it',
        () async {
      final cubit = Game2048Cubit(
        highScoreRepository: repository,
        random: Random(1),
        initialBoard: const [
          1024, 1024, 0, 0,
          0, 0, 0, 0,
          0, 0, 0, 0,
          0, 0, 0, 0,
        ],
      );
      addTearDown(cubit.close);

      await cubit.move(MoveDirection.left);

      expect(cubit.state.hasWon, isTrue);
      expect(cubit.state.showWinOverlay, isTrue);
      expect(cubit.state.score, 2048);

      cubit.continueAfterWin();
      expect(cubit.state.keepPlaying, isTrue);
      expect(cubit.state.showWinOverlay, isFalse);
    });

    test('startNewGame resets score and board while keeping bestScore',
        () async {
      final cubit = Game2048Cubit(
        highScoreRepository: repository,
        random: Random(1),
        initialBoard: const [
          8, 8, 0, 0,
          0, 0, 0, 0,
          0, 0, 0, 0,
          0, 0, 0, 0,
        ],
      );
      addTearDown(cubit.close);

      await cubit.move(MoveDirection.left);
      expect(cubit.state.score, 16);

      cubit.startNewGame();
      expect(cubit.state.score, 0);
      expect(cubit.state.bestScore, 16);
      expect(cubit.state.board.where((v) => v != 0).length, 2);
      expect(cubit.state.canUndo, isFalse);
      expect(cubit.state.canRedo, isFalse);
    });

    test('undo and redo are limited to 1 step each', () async {
      const initialBoard = [
        2, 2, 0, 0,
        0, 4, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
      ];
      final cubit = Game2048Cubit(
        highScoreRepository: repository,
        random: Random(1),
        initialBoard: initialBoard,
      );
      addTearDown(cubit.close);

      expect(cubit.state.canUndo, isFalse);
      expect(cubit.state.canRedo, isFalse);

      // Move 1
      await cubit.move(MoveDirection.left);
      final afterMove1Board = cubit.state.board;
      expect(cubit.state.score, 4);
      expect(cubit.state.canUndo, isTrue);

      // Move 2 (overwrites the 1-step undo slot)
      await cubit.move(MoveDirection.down);
      final afterMove2Board = cubit.state.board;
      expect(cubit.state.canUndo, isTrue);
      expect(cubit.state.canRedo, isFalse);

      // Undo once -> goes back to Move 1, cannot undo again
      cubit.undo();
      expect(cubit.state.board, afterMove1Board);
      expect(cubit.state.score, 4);
      expect(cubit.state.canUndo, isFalse);
      expect(cubit.state.canRedo, isTrue);

      // Second undo does nothing
      cubit.undo();
      expect(cubit.state.board, afterMove1Board);

      // Redo once -> goes forward to Move 2, cannot redo again
      cubit.redo();
      expect(cubit.state.board, afterMove2Board);
      expect(cubit.state.canUndo, isTrue);
      expect(cubit.state.canRedo, isFalse);

      // Second redo does nothing
      cubit.redo();
      expect(cubit.state.board, afterMove2Board);
    });

    test('reviveFiveMovesBack restores board from 5 moves ago and keeps score',
        () async {
      const initialBoard = [
        2, 2, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
        0, 0, 0, 0,
      ];
      final cubit = Game2048Cubit(
        highScoreRepository: repository,
        random: Random(7),
        initialBoard: initialBoard,
      );
      addTearDown(cubit.close);

      final snapshots = <List<int>>[initialBoard];
      const dirs = [
        MoveDirection.left,
        MoveDirection.down,
        MoveDirection.right,
        MoveDirection.up,
        MoveDirection.left,
        MoveDirection.down,
      ];
      for (final dir in dirs) {
        final before = cubit.state.board;
        await cubit.move(dir);
        if (cubit.state.board != before) {
          snapshots.add(cubit.state.board);
        }
      }

      final scoreBeforeRevive = cubit.state.score;
      expect(cubit.state.canRevive, isTrue);

      final expectedIndex = (snapshots.length - 1 - 5).clamp(0, snapshots.length - 1);
      cubit.reviveFiveMovesBack();

      expect(cubit.state.score, scoreBeforeRevive);
      expect(cubit.state.board, snapshots[expectedIndex]);
      expect(cubit.state.isGameOver, isFalse);
      expect(cubit.state.canRevive, isFalse);
    });
  });
}
