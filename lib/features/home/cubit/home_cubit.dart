import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/models/game_info.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/home/cubit/home_state.dart';

/// Loads and refreshes local high scores for all registered mini-games.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required HighScoreRepository highScoreRepository,
    required List<GameInfo> games,
  })  : _highScoreRepository = highScoreRepository,
        _games = games,
        super(const HomeState());

  final HighScoreRepository _highScoreRepository;
  final List<GameInfo> _games;

  /// Reads the latest saved high scores from [HighScoreRepository].
  void loadHighScores() {
    final scores = <String, int>{
      for (final game in _games)
        game.id: _highScoreRepository.getHighScore(game.id),
    };
    emit(HomeState(highScores: Map<String, int>.unmodifiable(scores)));
  }
}
