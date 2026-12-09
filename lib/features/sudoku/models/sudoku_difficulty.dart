/// Difficulty presets keeping clue counts within the standard 22–35 range.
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
}
