import 'package:equatable/equatable.dart';
import 'package:multi_game/features/chain_reaction/logic/chain_reaction_engine.dart';
import 'package:multi_game/features/chain_reaction/models/chain_cell.dart';

/// Immutable UI state for the Chain Reaction game.
class ChainReactionState extends Equatable {
  const ChainReactionState({
    required this.board,
    required this.playerCount,
    required this.currentPlayer,
    required this.bestScore,
    this.turnNumber = 0,
    this.eliminatedPlayers = const {},
    this.winnerId,
    this.score = 0,
    this.lastPlayedIndex,
    this.explodedIndices = const {},
    this.lastTransfers = const [],
    this.moveId = 0,
  });

  final List<ChainCell> board;
  final int playerCount;
  final int currentPlayer;
  final int bestScore;
  final int turnNumber;
  final Set<int> eliminatedPlayers;
  final int? winnerId;
  final int score;
  final int? lastPlayedIndex;
  final Set<int> explodedIndices;
  final List<ChainOrbTransfer> lastTransfers;
  final int moveId;

  bool get isGameOver => winnerId != null;

  ChainReactionState copyWith({
    List<ChainCell>? board,
    int? playerCount,
    int? currentPlayer,
    int? bestScore,
    int? turnNumber,
    Set<int>? eliminatedPlayers,
    int? winnerId,
    bool clearWinner = false,
    int? score,
    int? lastPlayedIndex,
    bool clearLastPlayed = false,
    Set<int>? explodedIndices,
    List<ChainOrbTransfer>? lastTransfers,
    int? moveId,
  }) {
    return ChainReactionState(
      board: board ?? this.board,
      playerCount: playerCount ?? this.playerCount,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      bestScore: bestScore ?? this.bestScore,
      turnNumber: turnNumber ?? this.turnNumber,
      eliminatedPlayers: eliminatedPlayers ?? this.eliminatedPlayers,
      winnerId: clearWinner ? null : (winnerId ?? this.winnerId),
      score: score ?? this.score,
      lastPlayedIndex: clearLastPlayed
          ? null
          : (lastPlayedIndex ?? this.lastPlayedIndex),
      explodedIndices: explodedIndices ?? this.explodedIndices,
      lastTransfers: lastTransfers ?? this.lastTransfers,
      moveId: moveId ?? this.moveId,
    );
  }

  @override
  List<Object?> get props => [
        board,
        playerCount,
        currentPlayer,
        bestScore,
        turnNumber,
        eliminatedPlayers,
        winnerId,
        score,
        lastPlayedIndex,
        explodedIndices,
        lastTransfers,
        moveId,
      ];
}
