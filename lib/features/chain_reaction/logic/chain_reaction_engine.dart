import 'dart:collection';

import 'package:multi_game/features/chain_reaction/models/chain_cell.dart';

/// Represents one orb flying from an exploding cell to a neighbor.
class ChainOrbTransfer {
  const ChainOrbTransfer({
    required this.fromIndex,
    required this.toIndex,
    required this.playerId,
  });

  final int fromIndex;
  final int toIndex;
  final int playerId;
}

/// Result of applying a single Chain Reaction move.
class ChainMoveResult {
  const ChainMoveResult({
    required this.board,
    required this.valid,
    required this.winnerId,
    required this.eliminatedPlayers,
    required this.explosionsCount,
    this.explodedIndices = const {},
    this.transfers = const [],
  });

  final List<ChainCell> board;
  final bool valid;
  final int? winnerId;
  final Set<int> eliminatedPlayers;
  final int explosionsCount;
  final Set<int> explodedIndices;
  final List<ChainOrbTransfer> transfers;
}

/// Pure rules engine for 9x6 Chain Reaction.
class ChainReactionEngine {
  const ChainReactionEngine._();

  static const int rows = 9;
  static const int cols = 6;
  static const int cellCount = rows * cols;

  /// Creates an empty 9x6 board.
  static List<ChainCell> createEmptyBoard() {
    return List<ChainCell>.unmodifiable(
      List<ChainCell>.filled(cellCount, const ChainCell()),
    );
  }

  /// Returns the orthogonal neighbors of cell [index].
  static List<int> neighborsOf(int index) {
    final row = index ~/ cols;
    final col = index % cols;
    final neighbors = <int>[];
    if (row > 0) neighbors.add((row - 1) * cols + col);
    if (row < rows - 1) neighbors.add((row + 1) * cols + col);
    if (col > 0) neighbors.add(row * cols + (col - 1));
    if (col < cols - 1) neighbors.add(row * cols + (col + 1));
    return neighbors;
  }

  /// Critical mass equals the number of orthogonal neighbors:
  /// 2 for corners, 3 for edges, 4 for interior cells.
  static int criticalMass(int index) => neighborsOf(index).length;

  /// Returns `true` if [playerId] can place an orb at [index].
  static bool isValidMove(List<ChainCell> board, int index, int playerId) {
    if (index < 0 || index >= cellCount) {
      return false;
    }
    final cell = board[index];
    return cell.owner == null || cell.owner == playerId;
  }

  /// Places an orb for [playerId] at [index] and resolves all cascading
  /// explosions, territory conversions, eliminations, and win checks.
  static ChainMoveResult applyMove({
    required List<ChainCell> board,
    required int index,
    required int playerId,
    required int playerCount,
    required bool allPlayersHavePlayed,
  }) {
    if (!isValidMove(board, index, playerId)) {
      return ChainMoveResult(
        board: board,
        valid: false,
        winnerId: null,
        eliminatedPlayers: const {},
        explosionsCount: 0,
      );
    }

    final working = List<ChainCell>.from(board);
    working[index] = ChainCell(
      owner: playerId,
      orbCount: working[index].orbCount + 1,
    );

    final queue = Queue<int>();
    final inQueue = <int>{};
    final explodedIndices = <int>{};
    final transfers = <ChainOrbTransfer>[];
    if (working[index].orbCount >= criticalMass(index)) {
      queue.add(index);
      inQueue.add(index);
    }

    var explosionsCount = 0;

    while (queue.isNotEmpty) {
      // Stop immediately if every player has played and only 1 player remains.
      if (allPlayersHavePlayed && _activePlayerCount(working) <= 1) {
        break;
      }

      final currentIdx = queue.removeFirst();
      inQueue.remove(currentIdx);

      final capacity = criticalMass(currentIdx);
      final currentCell = working[currentIdx];
      if (currentCell.orbCount < capacity) {
        continue;
      }

      explosionsCount++;
      explodedIndices.add(currentIdx);
      final remainingOrbs = currentCell.orbCount - capacity;
      working[currentIdx] = ChainCell(
        owner: remainingOrbs == 0 ? null : playerId,
        orbCount: remainingOrbs,
      );

      for (final neighborIdx in neighborsOf(currentIdx)) {
        transfers.add(
          ChainOrbTransfer(
            fromIndex: currentIdx,
            toIndex: neighborIdx,
            playerId: playerId,
          ),
        );
        final neighbor = working[neighborIdx];
        final nextOrbs = neighbor.orbCount + 1;
        working[neighborIdx] = ChainCell(
          owner: playerId,
          orbCount: nextOrbs,
        );
        if (nextOrbs >= criticalMass(neighborIdx) &&
            !inQueue.contains(neighborIdx)) {
          queue.add(neighborIdx);
          inQueue.add(neighborIdx);
        }
      }

      // If the exploding cell still has >= capacity (rare multi-feed), re-queue.
      if (remainingOrbs >= capacity && !inQueue.contains(currentIdx)) {
        queue.add(currentIdx);
        inQueue.add(currentIdx);
      }
    }

    final eliminated = <int>{};
    int? winnerId;

    if (allPlayersHavePlayed) {
      final orbTotals = _orbCountsByPlayer(working, playerCount);
      final alive = <int>[];
      for (var p = 0; p < playerCount; p++) {
        if ((orbTotals[p] ?? 0) == 0) {
          eliminated.add(p);
        } else {
          alive.add(p);
        }
      }
      if (alive.length == 1) {
        winnerId = alive.first;
      }
    }

    return ChainMoveResult(
      board: List<ChainCell>.unmodifiable(working),
      valid: true,
      winnerId: winnerId,
      eliminatedPlayers: Set<int>.unmodifiable(eliminated),
      explosionsCount: explosionsCount,
      explodedIndices: Set<int>.unmodifiable(explodedIndices),
      transfers: List<ChainOrbTransfer>.unmodifiable(transfers),
    );
  }

  static Map<int, int> _orbCountsByPlayer(
    List<ChainCell> board,
    int playerCount,
  ) {
    final counts = <int, int>{for (var p = 0; p < playerCount; p++) p: 0};
    for (final cell in board) {
      final owner = cell.owner;
      if (owner != null && cell.orbCount > 0) {
        counts[owner] = (counts[owner] ?? 0) + cell.orbCount;
      }
    }
    return counts;
  }

  static int _activePlayerCount(List<ChainCell> board) {
    final owners = <int>{};
    for (final cell in board) {
      if (cell.owner != null && cell.orbCount > 0) {
        owners.add(cell.owner!);
      }
    }
    return owners.length;
  }
}
