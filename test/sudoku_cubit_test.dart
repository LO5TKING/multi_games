import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/sudoku/cubit/sudoku_cubit.dart';
import 'package:multi_game/features/sudoku/logic/sudoku_engine.dart';
import 'package:multi_game/features/sudoku/models/sudoku_difficulty.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SudokuCubit', () {
    late HighScoreRepository repository;
    late SudokuPuzzle testPuzzle;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repository = HighScoreRepository(prefs);

      // Build a puzzle with exactly 2 empty cells for fast, deterministic tests.
      final solution = List<int>.filled(81, 0);
      SudokuEngine.solve(solution, random: Random(1));
      final initial = List<int>.from(solution);
      initial[0] = 0;
      initial[1] = 0;
      testPuzzle = SudokuPuzzle(
        initialBoard: List<int>.unmodifiable(initial),
        solution: List<int>.unmodifiable(solution),
      );
    });

    test('given clues are locked and cannot be overwritten or erased', () async {
      final cubit = SudokuCubit(
        highScoreRepository: repository,
        initialPuzzle: testPuzzle,
      );
      addTearDown(cubit.close);

      // Index 2 is a given clue.
      final givenValue = cubit.state.board[2];
      expect(givenValue, isNot(0));

      cubit.selectCell(2);
      await cubit.enterDigit((givenValue % 9) + 1);
      expect(cubit.state.board[2], givenValue);
      expect(cubit.state.mistakes, 0);

      cubit.eraseCell();
      expect(cubit.state.board[2], givenValue);
    });

    test('wrong digit increments mistakes and triggers game over at 3', () async {
      final cubit = SudokuCubit(
        highScoreRepository: repository,
        initialPuzzle: testPuzzle,
      );
      addTearDown(cubit.close);

      cubit.selectCell(0);
      final wrongDigit = (testPuzzle.solution[0] % 9) + 1;

      await cubit.enterDigit(wrongDigit);
      expect(cubit.state.mistakes, 1);
      expect(cubit.state.errorCellIndex, 0);
      expect(cubit.state.isGameOver, isFalse);

      await cubit.enterDigit(wrongDigit);
      expect(cubit.state.mistakes, 2);

      await cubit.enterDigit(wrongDigit);
      expect(cubit.state.mistakes, 3);
      expect(cubit.state.isGameOver, isTrue);
    });

    test('notes mode toggles pencil marks without affecting mistakes', () async {
      final cubit = SudokuCubit(
        highScoreRepository: repository,
        initialPuzzle: testPuzzle,
      );
      addTearDown(cubit.close);

      cubit.selectCell(0);
      cubit.toggleNotesMode();
      expect(cubit.state.isNotesMode, isTrue);

      await cubit.enterDigit(4);
      expect(cubit.state.notes[0], {4});
      expect(cubit.state.board[0], 0);
      expect(cubit.state.mistakes, 0);

      await cubit.enterDigit(4);
      expect(cubit.state.notes.containsKey(0), isFalse);
    });

    test('solving puzzle triggers win and saves high score', () async {
      final cubit = SudokuCubit(
        highScoreRepository: repository,
        initialDifficulty: SudokuDifficulty.medium,
        initialPuzzle: testPuzzle,
      );
      addTearDown(cubit.close);

      cubit.selectCell(0);
      await cubit.enterDigit(testPuzzle.solution[0]);
      expect(cubit.state.isWon, isFalse);

      cubit.selectCell(1);
      await cubit.enterDigit(testPuzzle.solution[1]);

      expect(cubit.state.isWon, isTrue);
      // 2 cells * 200 (100 * 2x medium) + 3 remaining lives * 200 = 1000
      expect(cubit.state.score, 1000);
      expect(cubit.state.bestScore, 1000);
      expect(repository.getHighScore(SudokuCubit.gameId), 1000);
    });

    test('difficulty scales every 7 levels and nextLevel advances progression', () {
      expect(SudokuDifficulty.medium.cluesForLevel(1), 30);
      expect(SudokuDifficulty.medium.cluesForLevel(2), 30);
      expect(SudokuDifficulty.medium.cluesForLevel(7), 30);
      expect(SudokuDifficulty.medium.cluesForLevel(8), 28);
      expect(SudokuDifficulty.medium.cluesForLevel(14), 28);
      expect(SudokuDifficulty.medium.cluesForLevel(15), 26);

      final cubit = SudokuCubit(
        highScoreRepository: repository,
        initialDifficulty: SudokuDifficulty.medium,
        initialPuzzle: testPuzzle,
      );
      addTearDown(cubit.close);

      expect(cubit.state.level, 1);
      cubit.nextLevel(nextPuzzle: testPuzzle);
      expect(cubit.state.level, 2);
      expect(cubit.state.isWon, isFalse);
      expect(cubit.state.mistakes, 0);

      cubit.startNewGame();
      expect(cubit.state.level, 1);
      expect(cubit.state.score, 0);
    });

    test('reviveResetMistakes resets lives without changing board or score',
        () async {
      final cubit = SudokuCubit(
        highScoreRepository: repository,
        initialPuzzle: testPuzzle,
      );
      addTearDown(cubit.close);

      // Fill cell 0 correctly first.
      cubit.selectCell(0);
      await cubit.enterDigit(testPuzzle.solution[0]);
      final boardAfterCorrect = List<int>.from(cubit.state.board);
      final scoreBeforeFail = cubit.state.score;

      // Make 3 mistakes on cell 1 to trigger game over.
      cubit.selectCell(1);
      final wrongDigit = (testPuzzle.solution[1] % 9) + 1;
      await cubit.enterDigit(wrongDigit);
      await cubit.enterDigit(wrongDigit);
      await cubit.enterDigit(wrongDigit);
      expect(cubit.state.isGameOver, isTrue);
      expect(cubit.state.mistakes, 3);

      cubit.reviveResetMistakes();
      expect(cubit.state.isGameOver, isFalse);
      expect(cubit.state.mistakes, 0);
      expect(cubit.state.board, boardAfterCorrect);
      expect(cubit.state.score, scoreBeforeFail);
    });

    test('applyHint fills selected empty cell and triggers win on last cell',
        () async {
      final cubit = SudokuCubit(
        highScoreRepository: repository,
        initialPuzzle: testPuzzle,
      );
      addTearDown(cubit.close);

      cubit.selectCell(0);
      await cubit.applyHint();
      expect(cubit.state.board[0], testPuzzle.solution[0]);
      expect(cubit.state.isWon, isFalse);

      await cubit.applyHint();
      expect(cubit.state.board[1], testPuzzle.solution[1]);
      expect(cubit.state.isWon, isTrue);
    });
  });
}
