import 'package:equatable/equatable.dart';
import 'package:multi_game/features/sudoku/models/sudoku_difficulty.dart';

/// Immutable UI state for the Sudoku game.
class SudokuState extends Equatable {
  const SudokuState({
    required this.initialBoard,
    required this.board,
    required this.solution,
    required this.difficulty,
    required this.score,
    required this.bestScore,
    this.level = 1,
    this.selectedIndex,
    this.errorCellIndex,
    this.mistakes = 0,
    this.maxMistakes = 3,
    this.isNotesMode = false,
    this.notes = const {},
    this.isWon = false,
    this.isGameOver = false,
  });

  final List<int> initialBoard;
  final List<int> board;
  final List<int> solution;
  final SudokuDifficulty difficulty;
  final int score;
  final int bestScore;
  final int level;
  final int? selectedIndex;
  final int? errorCellIndex;
  final int mistakes;
  final int maxMistakes;
  final bool isNotesMode;
  final Map<int, Set<int>> notes;
  final bool isWon;
  final bool isGameOver;

  bool isGiven(int index) => initialBoard[index] != 0;

  SudokuState copyWith({
    List<int>? initialBoard,
    List<int>? board,
    List<int>? solution,
    SudokuDifficulty? difficulty,
    int? score,
    int? bestScore,
    int? level,
    int? selectedIndex,
    bool clearSelected = false,
    int? errorCellIndex,
    bool clearError = false,
    int? mistakes,
    int? maxMistakes,
    bool? isNotesMode,
    Map<int, Set<int>>? notes,
    bool? isWon,
    bool? isGameOver,
  }) {
    return SudokuState(
      initialBoard: initialBoard ?? this.initialBoard,
      board: board ?? this.board,
      solution: solution ?? this.solution,
      difficulty: difficulty ?? this.difficulty,
      score: score ?? this.score,
      bestScore: bestScore ?? this.bestScore,
      level: level ?? this.level,
      selectedIndex:
          clearSelected ? null : (selectedIndex ?? this.selectedIndex),
      errorCellIndex:
          clearError ? null : (errorCellIndex ?? this.errorCellIndex),
      mistakes: mistakes ?? this.mistakes,
      maxMistakes: maxMistakes ?? this.maxMistakes,
      isNotesMode: isNotesMode ?? this.isNotesMode,
      notes: notes ?? this.notes,
      isWon: isWon ?? this.isWon,
      isGameOver: isGameOver ?? this.isGameOver,
    );
  }

  @override
  List<Object?> get props => [
        initialBoard,
        board,
        solution,
        difficulty,
        score,
        bestScore,
        level,
        selectedIndex,
        errorCellIndex,
        mistakes,
        maxMistakes,
        isNotesMode,
        notes,
        isWon,
        isGameOver,
      ];
}
