import 'package:equatable/equatable.dart';

/// Immutable UI state for the 2048 game.
class Game2048State extends Equatable {
  const Game2048State({
    required this.board,
    required this.score,
    required this.bestScore,
    this.hasWon = false,
    this.keepPlaying = false,
    this.isGameOver = false,
    this.lastSpawnedIndex,
    this.mergedIndices = const {},
    this.moveId = 0,
    this.canUndo = false,
    this.canRedo = false,
    this.canRevive = false,
  });

  final List<int> board;
  final int score;
  final int bestScore;
  final bool hasWon;
  final bool keepPlaying;
  final bool isGameOver;
  final int? lastSpawnedIndex;
  final Set<int> mergedIndices;
  final int moveId;
  final bool canUndo;
  final bool canRedo;
  final bool canRevive;

  /// Whether the win overlay should be shown right now.
  bool get showWinOverlay => hasWon && !keepPlaying;

  Game2048State copyWith({
    List<int>? board,
    int? score,
    int? bestScore,
    bool? hasWon,
    bool? keepPlaying,
    bool? isGameOver,
    int? lastSpawnedIndex,
    Set<int>? mergedIndices,
    int? moveId,
    bool? canUndo,
    bool? canRedo,
    bool? canRevive,
    bool clearLastSpawned = false,
  }) {
    return Game2048State(
      board: board ?? this.board,
      score: score ?? this.score,
      bestScore: bestScore ?? this.bestScore,
      hasWon: hasWon ?? this.hasWon,
      keepPlaying: keepPlaying ?? this.keepPlaying,
      isGameOver: isGameOver ?? this.isGameOver,
      lastSpawnedIndex: clearLastSpawned
          ? null
          : (lastSpawnedIndex ?? this.lastSpawnedIndex),
      mergedIndices: mergedIndices ?? this.mergedIndices,
      moveId: moveId ?? this.moveId,
      canUndo: canUndo ?? this.canUndo,
      canRedo: canRedo ?? this.canRedo,
      canRevive: canRevive ?? this.canRevive,
    );
  }

  @override
  List<Object?> get props => [
        board,
        score,
        bestScore,
        hasWon,
        keepPlaying,
        isGameOver,
        lastSpawnedIndex,
        mergedIndices,
        moveId,
        canUndo,
        canRedo,
        canRevive,
      ];
}
