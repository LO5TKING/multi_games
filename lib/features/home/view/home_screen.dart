import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/models/game_info.dart';
import 'package:multi_game/core/registry/game_registry.dart';
import 'package:multi_game/features/home/cubit/home_cubit.dart';
import 'package:multi_game/features/home/cubit/home_state.dart';

/// Home screen displaying available offline mini-games and their best scores.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openGame(BuildContext context, GameInfo game) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: game.screenBuilder),
    );
    if (context.mounted) {
      context.read<HomeCubit>().loadHighScores();
    }
  }

  @override
  Widget build(BuildContext context) {
    final games = GameRegistry.games;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mini Games',
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF776E65),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Offline arcade • High scores saved locally',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF8F7A66),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BlocBuilder<HomeCubit, HomeState>(
                  builder: (context, state) {
                    return GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: games.length,
                      itemBuilder: (context, index) {
                        final game = games[index];
                        final bestScore = state.highScoreFor(game.id);
                        return _GameTileCard(
                          game: game,
                          bestScore: bestScore,
                          onTap: () => _openGame(context, game),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameTileCard extends StatelessWidget {
  const _GameTileCard({
    required this.game,
    required this.bestScore,
    required this.onTap,
  });

  final GameInfo game;
  final int bestScore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFBBADA0),
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: game.accentColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      game.icon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8F7A66),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'BEST $bestScore',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                game.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFF9F6F2),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                game.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFEEE4DA),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
