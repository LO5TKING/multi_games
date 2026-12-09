import 'package:flutter_test/flutter_test.dart';
import 'package:multi_game/features/chain_reaction/logic/chain_reaction_engine.dart';
import 'package:multi_game/features/chain_reaction/models/chain_cell.dart';

void main() {
  group('ChainReactionEngine', () {
    test('criticalMass is 2 for corners, 3 for edges, 4 for interior', () {
      // Corner (0, 0)
      expect(ChainReactionEngine.criticalMass(0), 2);
      // Edge (0, 1)
      expect(ChainReactionEngine.criticalMass(1), 3);
      // Interior (1, 1) -> index 7
      expect(ChainReactionEngine.criticalMass(7), 4);
    });

    test('validates moves only on empty or same-owner cells', () {
      final board = List<ChainCell>.from(ChainReactionEngine.createEmptyBoard());
      board[0] = const ChainCell(owner: 0, orbCount: 1);
      board[1] = const ChainCell(owner: 1, orbCount: 1);

      expect(ChainReactionEngine.isValidMove(board, 2, 0), isTrue);
      expect(ChainReactionEngine.isValidMove(board, 0, 0), isTrue);
      expect(ChainReactionEngine.isValidMove(board, 1, 0), isFalse);
    });

    test('corner explosion resets cell and converts neighbor territory', () {
      final board = List<ChainCell>.from(ChainReactionEngine.createEmptyBoard());
      board[0] = const ChainCell(owner: 0, orbCount: 1);
      // Opponent owns neighbor at index 1 with 1 orb
      board[1] = const ChainCell(owner: 1, orbCount: 1);

      final result = ChainReactionEngine.applyMove(
        board: board,
        index: 0,
        playerId: 0,
        playerCount: 2,
        allPlayersHavePlayed: true,
      );

      expect(result.valid, isTrue);
      expect(result.explosionsCount, 1);
      // Exploded cell resets to 0 orbs and no owner
      expect(result.board[0], const ChainCell(owner: null, orbCount: 0));
      // Neighbor index 1 converted to player 0 and kept existing 1 orb + 1 = 2
      expect(result.board[1], const ChainCell(owner: 0, orbCount: 2));
      // Neighbor index 6 (below 0) gained 1 orb for player 0
      expect(result.board[6], const ChainCell(owner: 0, orbCount: 1));
      // Player 1 now has 0 orbs -> eliminated -> Player 0 wins!
      expect(result.eliminatedPlayers, {1});
      expect(result.winnerId, 0);
    });

    test('cascading explosion stops immediately when only one player remains',
        () {
      // Fill two adjacent corners at capacity - 1 for player 0 and 1 orb for player 1
      final board = List<ChainCell>.from(ChainReactionEngine.createEmptyBoard());
      board[0] = const ChainCell(owner: 0, orbCount: 1);
      board[1] = const ChainCell(owner: 1, orbCount: 2); // edge capacity 3

      final result = ChainReactionEngine.applyMove(
        board: board,
        index: 0,
        playerId: 0,
        playerCount: 2,
        allPlayersHavePlayed: true,
      );

      expect(result.valid, isTrue);
      expect(result.winnerId, 0);
    });
  });
}
