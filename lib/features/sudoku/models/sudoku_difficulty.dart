/// Difficulty presets keeping base clue counts within 24–35,
/// scaling down every 7 levels via [cluesForLevel].
enum SudokuDifficulty {
  easy(label: 'Easy', targetClues: 35, scoreMultiplier: 1),
  medium(label: 'Medium', targetClues: 30, scoreMultiplier: 2),
  hard(label: 'Hard', targetClues: 24, scoreMultiplier: 3);

  const SudokuDifficulty({
    required this.label,
    required this.targetClues,
    required this.scoreMultiplier,
  });

  final String label;
  final int targetClues;
  final int scoreMultiplier;

  /// Difficulty tier increases by 1 after every 7 levels (1-7: 0, 8-14: 1, ...).
  static int tierForLevel(int level) => ((level - 1).clamp(0, 1000)) ~/ 7;

  /// Returns the target clue count for [level], reducing clues by 2 per tier.
  int cluesForLevel(int level) =>
      (targetClues - (tierForLevel(level) * 2)).clamp(20, 38);

  /// Returns the score multiplier for [level], increasing by 1 per tier.
  int scoreMultiplierForLevel(int level) =>
      scoreMultiplier + tierForLevel(level);
}
