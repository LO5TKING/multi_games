import 'package:flutter/material.dart';
import 'package:multi_game/core/models/game_info.dart';
import 'package:multi_game/features/chain_reaction/cubit/chain_reaction_cubit.dart';
import 'package:multi_game/features/chain_reaction/view/chain_reaction_screen.dart';
import 'package:multi_game/features/game_2048/cubit/game_2048_cubit.dart';
import 'package:multi_game/features/game_2048/view/game_2048_screen.dart';
import 'package:multi_game/features/sudoku/cubit/sudoku_cubit.dart';
import 'package:multi_game/features/sudoku/view/sudoku_screen.dart';

/// Central registry of offline mini-games displayed on the home screen.
class GameRegistry {
  const GameRegistry._();

  static final List<GameInfo> games = [
    GameInfo(
      id: Game2048Cubit.gameId,
      title: '2048',
      subtitle: 'Slide & merge tiles to reach 2048',
      icon: Icons.grid_4x4_rounded,
      iconAsset: 'assets/images/icon_2048.png',
      accentColor: const Color(0xFFFF9F1C),
      screenBuilder: (_) => const Game2048Screen(),
    ),
    GameInfo(
      id: SudokuCubit.gameId,
      title: 'Sudoku',
      subtitle: 'Fill the 9x9 grid with no repeating digits',
      icon: Icons.grid_on_rounded,
      iconAsset: 'assets/images/icon_sudoku.png',
      accentColor: const Color(0xFF00D2FF),
      screenBuilder: (_) => const SudokuScreen(),
    ),
    GameInfo(
      id: ChainReactionCubit.gameId,
      title: 'Chain Reaction',
      subtitle: 'Trigger neon orb explosions to conquer the board',
      icon: Icons.bubble_chart_rounded,
      iconAsset: 'assets/images/icon_chain_reaction.png',
      accentColor: const Color(0xFFC926FF),
      screenBuilder: (_) => const ChainReactionScreen(),
    ),
  ];
}
