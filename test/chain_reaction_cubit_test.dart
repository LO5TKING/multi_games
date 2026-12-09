import 'package:flutter_test/flutter_test.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/chain_reaction/cubit/chain_reaction_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ChainReactionCubit', () {
    late HighScoreRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repository = HighScoreRepository(prefs);
    });

    test('alternates turns and rejects moves on opponent cells', () async {
      final cubit = ChainReactionCubit(highScoreRepository: repository);
      addTearDown(cubit.close);

      expect(cubit.state.currentPlayer, 0);
      await cubit.playCell(0);
      expect(cubit.state.currentPlayer, 1);

      // Player 1 tries to play on Player 0's cell (index 0) -> ignored
      await cubit.playCell(0);
      expect(cubit.state.currentPlayer, 1);
      expect(cubit.state.board[0].owner, 0);
    });

    test('winning a match persists high score to SharedPreferences', () async {
      final cubit = ChainReactionCubit(highScoreRepository: repository);
      addTearDown(cubit.close);

      // Turn 1: Player 0 places at corner (0) -> 1 orb
      await cubit.playCell(0);
      // Turn 2: Player 1 places at neighbor (1) -> 1 orb
      await cubit.playCell(1);
      // Turn 3: Player 0 places at corner (0) -> explodes! Converts (1) & (6)
      await cubit.playCell(0);

      expect(cubit.state.isGameOver, isTrue);
      expect(cubit.state.winnerId, 0);
      expect(cubit.state.score, greaterThan(0));
      expect(
        repository.getHighScore(ChainReactionCubit.gameId),
        cubit.state.score,
      );
    });
  });
}
