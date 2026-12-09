import 'package:shared_preferences/shared_preferences.dart';

/// Persists and retrieves per-game high scores locally using [SharedPreferences].
class HighScoreRepository {
  HighScoreRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyPrefix = 'high_score_';

  /// Returns the saved high score for [gameId], or `0` if none exists.
  int getHighScore(String gameId) {
    return _prefs.getInt('$_keyPrefix$gameId') ?? 0;
  }

  /// Saves [score] as the high score for [gameId] if it beats the current best.
  ///
  /// Returns `true` if a new high score was saved.
  Future<bool> saveHighScoreIfHigher(String gameId, int score) async {
    final currentBest = getHighScore(gameId);
    if (score <= currentBest) {
      return false;
    }
    return _prefs.setInt('$_keyPrefix$gameId', score);
  }
}
