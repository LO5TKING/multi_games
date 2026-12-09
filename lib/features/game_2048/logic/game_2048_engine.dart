import 'dart:math';

import 'package:multi_game/features/game_2048/models/move_direction.dart';

/// Result of applying a single slide move to a 4x4 2048 board.
class MoveResult {
  const MoveResult({
    required this.board,
    required this.scoreGained,
    required this.moved,
    this.mergedIndices = const {},
  });

  final List<int> board;
  final int scoreGained;
  final bool moved;
  final Set<int> mergedIndices;
}

/// Result of spawning a new tile on the board.
class SpawnResult {
  const SpawnResult({
    required this.board,
    required this.spawnedIndex,
  });

  final List<int> board;
  final int? spawnedIndex;
}

/// Pure, stateless game rules for 2048 on a 4x4 grid (16-element flat list).
class Game2048Engine {
  const Game2048Engine._();

  static const int gridSize = 4;
  static const int cellCount = gridSize * gridSize;

  /// Creates an initial 4x4 board with two randomly placed tiles.
  static List<int> createInitialBoard(Random random) {
    var board = List<int>.filled(cellCount, 0);
    board = spawnRandomTile(board, random).board;
    board = spawnRandomTile(board, random).board;
    return List<int>.unmodifiable(board);
  }

  /// Slides and merges all tiles in [direction].
  ///
  /// Each merged tile can merge at most once per move.
  static MoveResult move(List<int> board, MoveDirection direction) {
    assert(board.length == cellCount, 'Board must have exactly 16 cells.');

    final nextBoard = List<int>.filled(cellCount, 0);
    final mergedIndices = <int>{};
    var totalScoreGained = 0;

    for (var lineIndex = 0; lineIndex < gridSize; lineIndex++) {
      final indices = _lineIndices(lineIndex, direction);
      final lineValues = [for (final idx in indices) board[idx]];
      final merged = _mergeLine(lineValues);

      totalScoreGained += merged.scoreGained;
      for (var i = 0; i < gridSize; i++) {
        nextBoard[indices[i]] = merged.line[i];
      }
      for (final pos in merged.mergedPositions) {
        mergedIndices.add(indices[pos]);
      }
    }

    var moved = false;
    for (var i = 0; i < cellCount; i++) {
      if (board[i] != nextBoard[i]) {
        moved = true;
        break;
      }
    }

    return MoveResult(
      board: List<int>.unmodifiable(nextBoard),
      scoreGained: totalScoreGained,
      moved: moved,
      mergedIndices: Set<int>.unmodifiable(mergedIndices),
    );
  }

  /// Spawns a `2` (90% chance) or `4` (10% chance) into a random empty cell.
  static SpawnResult spawnRandomTile(List<int> board, Random random) {
    final emptyIndices = <int>[];
    for (var i = 0; i < cellCount; i++) {
      if (board[i] == 0) {
        emptyIndices.add(i);
      }
    }

    if (emptyIndices.isEmpty) {
      return SpawnResult(
        board: List<int>.unmodifiable(board),
        spawnedIndex: null,
      );
    }

    final targetIndex = emptyIndices[random.nextInt(emptyIndices.length)];
    final value = random.nextDouble() < 0.9 ? 2 : 4;

    final nextBoard = List<int>.from(board);
    nextBoard[targetIndex] = value;

    return SpawnResult(
      board: List<int>.unmodifiable(nextBoard),
      spawnedIndex: targetIndex,
    );
  }

  /// Returns `true` if any tile on the board has reached at least 2048.
  static bool hasReached2048(List<int> board) {
    for (final value in board) {
      if (value >= 2048) {
        return true;
      }
    }
    return false;
  }

  /// Returns `true` if at least one empty cell or valid merge remains.
  static bool canMove(List<int> board) {
    for (var row = 0; row < gridSize; row++) {
      for (var col = 0; col < gridSize; col++) {
        final idx = row * gridSize + col;
        final value = board[idx];
        if (value == 0) {
          return true;
        }
        if (col + 1 < gridSize && board[idx + 1] == value) {
          return true;
        }
        if (row + 1 < gridSize && board[idx + gridSize] == value) {
          return true;
        }
      }
    }
    return false;
  }

  /// Returns the 4 board indices ordered from the target edge inward.
  static List<int> _lineIndices(int lineIndex, MoveDirection direction) {
    switch (direction) {
      case MoveDirection.left:
        return [for (var col = 0; col < gridSize; col++) lineIndex * gridSize + col];
      case MoveDirection.right:
        return [
          for (var col = gridSize - 1; col >= 0; col--)
            lineIndex * gridSize + col,
        ];
      case MoveDirection.up:
        return [for (var row = 0; row < gridSize; row++) row * gridSize + lineIndex];
      case MoveDirection.down:
        return [
          for (var row = gridSize - 1; row >= 0; row--)
            row * gridSize + lineIndex,
        ];
    }
  }

  /// Compresses non-zero values toward index 0 and merges adjacent pairs once.
  static ({List<int> line, int scoreGained, Set<int> mergedPositions})
      _mergeLine(List<int> line) {
    final nonZero = [
      for (final value in line)
        if (value != 0) value,
    ];

    final result = <int>[];
    final mergedPositions = <int>{};
    var scoreGained = 0;
    var i = 0;

    while (i < nonZero.length) {
      if (i + 1 < nonZero.length && nonZero[i] == nonZero[i + 1]) {
        final mergedValue = nonZero[i] * 2;
        mergedPositions.add(result.length);
        result.add(mergedValue);
        scoreGained += mergedValue;
        i += 2; // Skip both merged tiles so neither merges again this move.
      } else {
        result.add(nonZero[i]);
        i += 1;
      }
    }

    while (result.length < gridSize) {
      result.add(0);
    }

    return (
      line: result,
      scoreGained: scoreGained,
      mergedPositions: mergedPositions,
    );
  }
}
