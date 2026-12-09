import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/chain_reaction/cubit/chain_reaction_state.dart';
import 'package:multi_game/features/chain_reaction/logic/chain_reaction_engine.dart';

/// Manages turns, cascading explosions, eliminations, and high scores for Chain Reaction.
class ChainReactionCubit extends Cubit<ChainReactionState> {
  ChainReactionCubit({
    required HighScoreRepository highScoreRepository,
    int initialPlayerCount = 2,
  })  : _highScoreRepository = highScoreRepository,
        super(
          ChainReactionState(
            board: ChainReactionEngine.createEmptyBoard(),
            playerCount: initialPlayerCount.clamp(2, 4),
            currentPlayer: 0,
            bestScore: highScoreRepository.getHighScore(gameId),
          ),
        );

  static const String gameId = 'game_chain_reaction';

  final HighScoreRepository _highScoreRepository;

  /// Starts a fresh match with [playerCount] (2–4 players, defaults to current).
  void startNewGame({int? playerCount}) {
    final count = (playerCount ?? state.playerCount).clamp(2, 4);
    emit(
      ChainReactionState(
        board: ChainReactionEngine.createEmptyBoard(),
        playerCount: count,
        currentPlayer: 0,
        bestScore: _highScoreRepository.getHighScore(gameId),
        moveId: state.moveId + 1,
      ),
    );
  }

  /// Places an orb for the current player at [index] if the move is legal.
  Future<void> playCell(int index) async {
    if (state.isGameOver) {
      return;
    }

    final nextTurnNumber = state.turnNumber + 1;
    final allPlayersHavePlayed = nextTurnNumber >= state.playerCount;

    final result = ChainReactionEngine.applyMove(
      board: state.board,
      index: index,
      playerId: state.currentPlayer,
      playerCount: state.playerCount,
      allPlayersHavePlayed: allPlayersHavePlayed,
    );

    if (!result.valid) {
      return;
    }

    var nextScore = state.score + 10 + (result.explosionsCount * 25);
    if (result.winnerId != null) {
      final totalWinnerOrbs = result.board.fold<int>(
        0,
        (sum, cell) =>
            cell.owner == result.winnerId ? sum + cell.orbCount : sum,
      );
      nextScore += totalWinnerOrbs * 50;
    }

    final nextBest =
        nextScore > state.bestScore ? nextScore : state.bestScore;
    if (nextBest > state.bestScore) {
      await _highScoreRepository.saveHighScoreIfHigher(gameId, nextBest);
    }

    var nextPlayer = state.currentPlayer;
    if (result.winnerId == null) {
      for (var offset = 1; offset <= state.playerCount; offset++) {
        final candidate = (state.currentPlayer + offset) % state.playerCount;
        if (!result.eliminatedPlayers.contains(candidate)) {
          nextPlayer = candidate;
          break;
        }
      }
    }

    emit(
      state.copyWith(
        board: result.board,
        currentPlayer: nextPlayer,
        turnNumber: nextTurnNumber,
        eliminatedPlayers: result.eliminatedPlayers,
        winnerId: result.winnerId,
        score: nextScore,
        bestScore: nextBest,
        lastPlayedIndex: index,
        explodedIndices: result.explodedIndices,
        lastTransfers: result.transfers,
        moveId: state.moveId + 1,
      ),
    );
  }
}
