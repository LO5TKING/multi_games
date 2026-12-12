import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/sudoku/cubit/sudoku_state.dart';
import 'package:multi_game/features/sudoku/logic/sudoku_engine.dart';
import 'package:multi_game/features/sudoku/models/sudoku_difficulty.dart';

/// Manages Sudoku puzzle generation, validation, notes, mistakes, and scoring.
class SudokuCubit extends Cubit<SudokuState> {
  SudokuCubit({
    required HighScoreRepository highScoreRepository,
    Random? random,
    SudokuDifficulty initialDifficulty = SudokuDifficulty.medium,
    int initialLevel = 1,
    SudokuPuzzle? initialPuzzle,
  })  : _highScoreRepository = highScoreRepository,
        _random = random ?? Random(),
        super(
          _buildInitialState(
            highScoreRepository: highScoreRepository,
            random: random ?? Random(),
            difficulty: initialDifficulty,
            level: initialLevel,
            puzzle: initialPuzzle,
          ),
        );

  static const String gameId = 'game_sudoku';

  final HighScoreRepository _highScoreRepository;
  final Random _random;

  static SudokuState _buildInitialState({
    required HighScoreRepository highScoreRepository,
    required Random random,
    required SudokuDifficulty difficulty,
    int level = 1,
    int score = 0,
    SudokuPuzzle? puzzle,
  }) {
    final generated = puzzle ??
        SudokuEngine.generatePuzzle(
          random,
          targetClues: difficulty.cluesForLevel(level),
        );
    return SudokuState(
      initialBoard: generated.initialBoard,
      board: List<int>.unmodifiable(generated.initialBoard),
      solution: generated.solution,
      difficulty: difficulty,
      score: score,
      bestScore: highScoreRepository.getHighScore(gameId),
      level: level,
    );
  }

  /// Starts a fresh Sudoku puzzle at level 1 and [difficulty] (defaults to current).
  void startNewGame({SudokuDifficulty? difficulty}) {
    final targetDifficulty = difficulty ?? state.difficulty;
    emit(
      _buildInitialState(
        highScoreRepository: _highScoreRepository,
        random: _random,
        difficulty: targetDifficulty,
        level: 1,
        score: 0,
      ),
    );
  }

  /// Advances to the next level, scaling difficulty every 7 levels.
  void nextLevel({SudokuPuzzle? nextPuzzle}) {
    final upcomingLevel = state.level + 1;
    emit(
      _buildInitialState(
        highScoreRepository: _highScoreRepository,
        random: _random,
        difficulty: state.difficulty,
        level: upcomingLevel,
        score: state.score,
        puzzle: nextPuzzle,
      ),
    );
  }

  /// Selects a cell on the 9x9 grid.
  void selectCell(int index) {
    if (index < 0 || index >= SudokuEngine.cellCount) {
      return;
    }
    emit(state.copyWith(selectedIndex: index, clearError: true));
  }

  /// Toggles pencil-mark notes mode.
  void toggleNotesMode() {
    emit(state.copyWith(isNotesMode: !state.isNotesMode));
  }

  /// Enters [digit] (1–9) into the currently selected cell.
  Future<void> enterDigit(int digit) async {
    if (digit < 1 || digit > 9) {
      return;
    }
    if (state.isWon || state.isGameOver) {
      return;
    }
    final index = state.selectedIndex;
    if (index == null || state.isGiven(index)) {
      return;
    }

    // Pencil marks mode: toggle candidate digit on empty cells.
    if (state.isNotesMode) {
      if (state.board[index] != 0) {
        return;
      }
      final updatedNotes = <int, Set<int>>{
        for (final entry in state.notes.entries)
          entry.key: Set<int>.from(entry.value),
      };
      final cellNotes = updatedNotes.putIfAbsent(index, () => <int>{});
      if (!cellNotes.add(digit)) {
        cellNotes.remove(digit);
      }
      if (cellNotes.isEmpty) {
        updatedNotes.remove(index);
      }
      emit(state.copyWith(notes: updatedNotes, clearError: true));
      return;
    }

    // Already filled with the same digit -> no-op.
    if (state.board[index] == digit) {
      return;
    }

    // Immediate validation against the unique solution.
    if (digit != state.solution[index]) {
      final nextMistakes = state.mistakes + 1;
      emit(
        state.copyWith(
          mistakes: nextMistakes,
          errorCellIndex: index,
          isGameOver: nextMistakes >= state.maxMistakes,
        ),
      );
      return;
    }

    final nextBoard = List<int>.from(state.board);
    nextBoard[index] = digit;

    final updatedNotes = _removePeerNotes(state.notes, index, digit);
    final won = SudokuEngine.isSolved(nextBoard);

    var nextScore = state.score +
        (100 * state.difficulty.scoreMultiplierForLevel(state.level));
    if (won) {
      nextScore += (state.maxMistakes - state.mistakes) * 200;
    }

    final nextBest =
        nextScore > state.bestScore ? nextScore : state.bestScore;
    if (nextBest > state.bestScore) {
      await _highScoreRepository.saveHighScoreIfHigher(gameId, nextBest);
    }

    emit(
      state.copyWith(
        board: List<int>.unmodifiable(nextBoard),
        notes: updatedNotes,
        score: nextScore,
        bestScore: nextBest,
        isWon: won,
        clearError: true,
      ),
    );
  }

  /// Clears a non-given cell's value or its pencil marks.
  void eraseCell() {
    if (state.isWon || state.isGameOver) {
      return;
    }
    final index = state.selectedIndex;
    if (index == null || state.isGiven(index)) {
      return;
    }

    if (state.board[index] != 0) {
      final nextBoard = List<int>.from(state.board);
      nextBoard[index] = 0;
      emit(
        state.copyWith(
          board: List<int>.unmodifiable(nextBoard),
          clearError: true,
        ),
      );
      return;
    }

    if (state.notes.containsKey(index)) {
      final updatedNotes = <int, Set<int>>{
        for (final entry in state.notes.entries)
          if (entry.key != index) entry.key: Set<int>.from(entry.value),
      };
      emit(state.copyWith(notes: updatedNotes, clearError: true));
    }
  }

  /// Resets mistakes (lives) after watching a rewarded ad without altering
  /// any placed numbers, notes, score, or level.
  void reviveResetMistakes() {
    if (!state.isGameOver) {
      return;
    }
    emit(
      state.copyWith(
        mistakes: 0,
        isGameOver: false,
        clearError: true,
      ),
    );
  }

  /// Fills one empty cell (selected empty cell if any, otherwise the first
  /// empty cell) with the correct digit after watching a rewarded ad.
  Future<void> applyHint() async {
    if (state.isWon || state.isGameOver) {
      return;
    }
    int? targetIndex = state.selectedIndex;
    if (targetIndex == null || state.board[targetIndex] != 0) {
      final firstEmpty = state.board.indexOf(0);
      if (firstEmpty == -1) {
        return;
      }
      targetIndex = firstEmpty;
    }

    final digit = state.solution[targetIndex];
    final nextBoard = List<int>.from(state.board);
    nextBoard[targetIndex] = digit;

    final updatedNotes = _removePeerNotes(state.notes, targetIndex, digit);
    final won = SudokuEngine.isSolved(nextBoard);

    var nextScore = state.score;
    if (won) {
      nextScore += (state.maxMistakes - state.mistakes) * 200;
    }
    final nextBest =
        nextScore > state.bestScore ? nextScore : state.bestScore;
    if (nextBest > state.bestScore) {
      await _highScoreRepository.saveHighScoreIfHigher(gameId, nextBest);
    }

    emit(
      state.copyWith(
        board: List<int>.unmodifiable(nextBoard),
        notes: updatedNotes,
        selectedIndex: targetIndex,
        score: nextScore,
        bestScore: nextBest,
        isWon: won,
        clearError: true,
      ),
    );
  }

  /// Removes [digit] from notes in the same cell, row, column, and 3x3 box.
  Map<int, Set<int>> _removePeerNotes(
    Map<int, Set<int>> currentNotes,
    int placedIndex,
    int digit,
  ) {
    final placedRow = placedIndex ~/ SudokuEngine.gridSize;
    final placedCol = placedIndex % SudokuEngine.gridSize;
    final placedBoxRow = placedRow ~/ SudokuEngine.boxSize;
    final placedBoxCol = placedCol ~/ SudokuEngine.boxSize;

    final updated = <int, Set<int>>{};
    for (final entry in currentNotes.entries) {
      final idx = entry.key;
      if (idx == placedIndex) {
        continue;
      }
      final r = idx ~/ SudokuEngine.gridSize;
      final c = idx % SudokuEngine.gridSize;
      final samePeer = r == placedRow ||
          c == placedCol ||
          (r ~/ SudokuEngine.boxSize == placedBoxRow &&
              c ~/ SudokuEngine.boxSize == placedBoxCol);

      final nextSet = Set<int>.from(entry.value);
      if (samePeer) {
        nextSet.remove(digit);
      }
      if (nextSet.isNotEmpty) {
        updated[idx] = nextSet;
      }
    }
    return updated;
  }
}
