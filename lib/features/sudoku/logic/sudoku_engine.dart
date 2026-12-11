import 'dart:math';

/// A generated Sudoku puzzle paired with its unique 9x9 solution.
class SudokuPuzzle {
  const SudokuPuzzle({
    required this.initialBoard,
    required this.solution,
  });

  final List<int> initialBoard;
  final List<int> solution;
}

/// Pure Sudoku rules, backtracking solver, uniqueness checker, and generator.
class SudokuEngine {
  const SudokuEngine._();

  static const int gridSize = 9;
  static const int boxSize = 3;
  static const int cellCount = gridSize * gridSize;

  /// Checks whether placing [value] (1–9) at ([row], [col]) satisfies row,
  /// column, and 3x3 box uniqueness constraints.
  static bool isValidPlacement(
    List<int> board,
    int row,
    int col,
    int value,
  ) {
    if (value < 1 || value > 9) {
      return false;
    }

    // Row & column checks.
    for (var i = 0; i < gridSize; i++) {
      if (i != col && board[row * gridSize + i] == value) {
        return false;
      }
      if (i != row && board[i * gridSize + col] == value) {
        return false;
      }
    }

    // 3x3 box check.
    final boxStartRow = (row ~/ boxSize) * boxSize;
    final boxStartCol = (col ~/ boxSize) * boxSize;
    for (var r = boxStartRow; r < boxStartRow + boxSize; r++) {
      for (var c = boxStartCol; c < boxStartCol + boxSize; c++) {
        if ((r != row || c != col) && board[r * gridSize + c] == value) {
          return false;
        }
      }
    }

    return true;
  }

  /// Returns `true` when all 81 cells hold 1–9 and every row, column, and
  /// 3x3 box contains each digit 1–9 exactly once.
  static bool isSolved(List<int> board) {
    if (board.length != cellCount) {
      return false;
    }
    for (var row = 0; row < gridSize; row++) {
      for (var col = 0; col < gridSize; col++) {
        final value = board[row * gridSize + col];
        if (value < 1 || value > 9) {
          return false;
        }
        if (!isValidPlacement(board, row, col, value)) {
          return false;
        }
      }
    }
    return true;
  }

  /// Solves [board] in-place via backtracking. Returns `true` if solved.
  static bool solve(List<int> board, {Random? random}) {
    final emptyIdx = _findBestEmptyCell(board);
    if (emptyIdx == -1) {
      return true;
    }

    final row = emptyIdx ~/ gridSize;
    final col = emptyIdx % gridSize;
    final candidates = [1, 2, 3, 4, 5, 6, 7, 8, 9];
    if (random != null) {
      candidates.shuffle(random);
    }

    for (final value in candidates) {
      if (isValidPlacement(board, row, col, value)) {
        board[emptyIdx] = value;
        if (solve(board, random: random)) {
          return true;
        }
        board[emptyIdx] = 0;
      }
    }

    return false;
  }

  /// Counts valid solutions for [board], stopping early once [limit] is reached.
  static int countSolutions(List<int> board, {int limit = 2}) {
    final working = List<int>.from(board);
    return _countSolutionsRecursive(working, limit);
  }

  static int _countSolutionsRecursive(List<int> board, int limit) {
    final emptyIdx = _findBestEmptyCell(board);
    if (emptyIdx == -1) {
      return 1;
    }

    final row = emptyIdx ~/ gridSize;
    final col = emptyIdx % gridSize;
    var count = 0;

    for (var value = 1; value <= 9; value++) {
      if (isValidPlacement(board, row, col, value)) {
        board[emptyIdx] = value;
        count += _countSolutionsRecursive(board, limit - count);
        board[emptyIdx] = 0;
        if (count >= limit) {
          return count;
        }
      }
    }

    return count;
  }

  /// Picks the empty cell with the fewest valid candidates (MRV heuristic).
  static int _findBestEmptyCell(List<int> board) {
    var bestIdx = -1;
    var fewestCandidates = 10;

    for (var idx = 0; idx < cellCount; idx++) {
      if (board[idx] != 0) {
        continue;
      }
      final row = idx ~/ gridSize;
      final col = idx % gridSize;
      var candidateCount = 0;
      for (var value = 1; value <= 9; value++) {
        if (isValidPlacement(board, row, col, value)) {
          candidateCount++;
        }
      }
      if (candidateCount == 0) {
        return idx; // Dead end; fail fast.
      }
      if (candidateCount < fewestCandidates) {
        fewestCandidates = candidateCount;
        bestIdx = idx;
        if (fewestCandidates == 1) {
          return bestIdx;
        }
      }
    }

    return bestIdx;
  }

  /// Generates a dynamic Sudoku puzzle with [targetClues] (clamped to 20–38)
  /// using recursive backtracking for both board construction and clue removal,
  /// guaranteed to have a unique solution.
  static SudokuPuzzle generatePuzzle(
    Random random, {
    int targetClues = 30,
  }) {
    final clampedClues = targetClues.clamp(20, 38);
    final solution = List<int>.filled(cellCount, 0);
    solve(solution, random: random);

    final puzzle = List<int>.from(solution);
    final indices = List<int>.generate(cellCount, (i) => i)..shuffle(random);
    _digCluesRecursive(puzzle, indices, 0, cellCount, clampedClues);

    return SudokuPuzzle(
      initialBoard: List<int>.unmodifiable(puzzle),
      solution: List<int>.unmodifiable(solution),
    );
  }

  /// Recursively removes clues from [puzzle] along [indices] while preserving
  /// a unique solution, stopping once [targetClues] is reached.
  static void _digCluesRecursive(
    List<int> puzzle,
    List<int> indices,
    int cursor,
    int currentClues,
    int targetClues,
  ) {
    if (currentClues <= targetClues || cursor >= indices.length) {
      return;
    }

    final idx = indices[cursor];
    final backup = puzzle[idx];
    puzzle[idx] = 0;

    final nextClues =
        countSolutions(puzzle, limit: 2) == 1 ? currentClues - 1 : currentClues;
    if (nextClues == currentClues) {
      puzzle[idx] = backup;
    }

    _digCluesRecursive(puzzle, indices, cursor + 1, nextClues, targetClues);
  }
}
