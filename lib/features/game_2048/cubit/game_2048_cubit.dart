import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/game_2048/cubit/game_2048_state.dart';
import 'package:multi_game/features/game_2048/logic/game_2048_engine.dart';
import 'package:multi_game/features/game_2048/models/move_direction.dart';

/// Manages 2048 game state, moves, scoring, and local high-score persistence.
class Game2048Cubit extends Cubit<Game2048State> {
  Game2048Cubit({
    required HighScoreRepository highScoreRepository,
    Random? random,
    List<int>? initialBoard,
  })  : _highScoreRepository = highScoreRepository,
        _random = random ?? Random(),
        super(
          Game2048State(
            board: initialBoard != null
                ? List<int>.unmodifiable(initialBoard)
                : Game2048Engine.createInitialBoard(random ?? Random()),
            score: 0,
            bestScore: highScoreRepository.getHighScore(gameId),
          ),
        );

  static const String gameId = 'game_2048';
  static const int reviveMoveSteps = 5;

  final HighScoreRepository _highScoreRepository;
  final Random _random;
  final List<_GameSnapshot> _history = [];
  _GameSnapshot? _undoSnapshot;
  _GameSnapshot? _redoSnapshot;

  /// Resets the board and score while preserving the saved best score.
  void startNewGame() {
    _history.clear();
    _undoSnapshot = null;
    _redoSnapshot = null;
    final best = _highScoreRepository.getHighScore(gameId);
    emit(
      Game2048State(
        board: Game2048Engine.createInitialBoard(_random),
        score: 0,
        bestScore: best,
        moveId: state.moveId + 1,
      ),
    );
  }

  /// Continues after game over by restoring the board up to 5 moves earlier
  /// while keeping the player's current [score].
  void reviveFiveMovesBack() {
    if (_history.isEmpty) {
      return;
    }
    final targetSnapshot = _history.first;
    _history.clear();
    _undoSnapshot = null;
    _redoSnapshot = null;
    emit(
      state.copyWith(
        board: targetSnapshot.board,
        hasWon: targetSnapshot.hasWon,
        keepPlaying: targetSnapshot.keepPlaying,
        isGameOver: false,
        mergedIndices: const {},
        clearLastSpawned: true,
        moveId: state.moveId + 1,
        canUndo: false,
        canRedo: false,
        canRevive: false,
      ),
    );
  }

  /// Steps back one move if available (limited to 1 step).
  void undo() {
    final previous = _undoSnapshot;
    if (previous == null) {
      return;
    }
    _redoSnapshot = _GameSnapshot.fromState(state);
    _undoSnapshot = null;
    if (_history.isNotEmpty) {
      _history.removeLast();
    }
    emit(
      previous.toState(
        bestScore: state.bestScore,
        moveId: state.moveId + 1,
        canUndo: false,
        canRedo: true,
        canRevive: _history.isNotEmpty,
      ),
    );
  }

  /// Re-applies the undone move if available (limited to 1 step).
  void redo() {
    final next = _redoSnapshot;
    if (next == null) {
      return;
    }
    final currentSnapshot = _GameSnapshot.fromState(state);
    _undoSnapshot = currentSnapshot;
    _pushHistory(currentSnapshot);
    _redoSnapshot = null;
    emit(
      next.toState(
        bestScore: state.bestScore,
        moveId: state.moveId + 1,
        canUndo: true,
        canRedo: false,
        canRevive: _history.isNotEmpty,
      ),
    );
  }

  void _pushHistory(_GameSnapshot snapshot) {
    _history.add(snapshot);
    if (_history.length > reviveMoveSteps) {
      _history.removeAt(0);
    }
  }

  /// Dismisses the win overlay so the player can keep playing for higher tiles.
  void continueAfterWin() {
    if (!state.hasWon || state.keepPlaying) {
      return;
    }
    emit(state.copyWith(keepPlaying: true));
  }

  /// Attempts to slide and merge tiles in [direction].
  Future<void> move(MoveDirection direction) async {
    if (state.isGameOver || state.showWinOverlay) {
      return;
    }

    final moveResult = Game2048Engine.move(state.board, direction);
    if (!moveResult.moved) {
      return;
    }

    final spawnResult = Game2048Engine.spawnRandomTile(
      moveResult.board,
      _random,
    );

    final currentSnapshot = _GameSnapshot.fromState(state);
    _undoSnapshot = currentSnapshot;
    _pushHistory(currentSnapshot);
    _redoSnapshot = null;

    final nextScore = state.score + moveResult.scoreGained;
    final nextBest =
        nextScore > state.bestScore ? nextScore : state.bestScore;

    if (nextBest > state.bestScore) {
      await _highScoreRepository.saveHighScoreIfHigher(gameId, nextBest);
    }

    final reached2048 =
        state.hasWon || Game2048Engine.hasReached2048(spawnResult.board);
    final gameOver = !Game2048Engine.canMove(spawnResult.board);

    emit(
      state.copyWith(
        board: spawnResult.board,
        score: nextScore,
        bestScore: nextBest,
        hasWon: reached2048,
        isGameOver: gameOver,
        lastSpawnedIndex: spawnResult.spawnedIndex,
        mergedIndices: moveResult.mergedIndices,
        moveId: state.moveId + 1,
        canUndo: true,
        canRedo: false,
        canRevive: _history.isNotEmpty,
      ),
    );
  }
}

class _GameSnapshot {
  const _GameSnapshot({
    required this.board,
    required this.score,
    required this.hasWon,
    required this.keepPlaying,
    required this.isGameOver,
    required this.lastSpawnedIndex,
    required this.mergedIndices,
  });

  factory _GameSnapshot.fromState(Game2048State state) {
    return _GameSnapshot(
      board: state.board,
      score: state.score,
      hasWon: state.hasWon,
      keepPlaying: state.keepPlaying,
      isGameOver: state.isGameOver,
      lastSpawnedIndex: state.lastSpawnedIndex,
      mergedIndices: state.mergedIndices,
    );
  }

  final List<int> board;
  final int score;
  final bool hasWon;
  final bool keepPlaying;
  final bool isGameOver;
  final int? lastSpawnedIndex;
  final Set<int> mergedIndices;

  Game2048State toState({
    required int bestScore,
    required int moveId,
    required bool canUndo,
    required bool canRedo,
    bool canRevive = false,
  }) {
    return Game2048State(
      board: board,
      score: score,
      bestScore: bestScore,
      hasWon: hasWon,
      keepPlaying: keepPlaying,
      isGameOver: isGameOver,
      lastSpawnedIndex: lastSpawnedIndex,
      mergedIndices: mergedIndices,
      moveId: moveId,
      canUndo: canUndo,
      canRedo: canRedo,
      canRevive: canRevive,
    );
  }
}
