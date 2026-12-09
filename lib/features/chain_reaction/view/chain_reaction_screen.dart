import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/chain_reaction/cubit/chain_reaction_cubit.dart';
import 'package:multi_game/features/chain_reaction/cubit/chain_reaction_state.dart';
import 'package:multi_game/features/chain_reaction/logic/chain_reaction_engine.dart';
import 'package:multi_game/features/chain_reaction/models/chain_cell.dart';

/// Neon color palette for Chain Reaction players on a pure black background.
class NeonPalette {
  const NeonPalette._();

  static const List<Color> playerColors = [
    Color(0xFF00F5FF), // Cyan Neon
    Color(0xFFFF1E3C), // Red Neon
    Color(0xFF39FF14), // Lime Neon
    Color(0xFFFFE600), // Yellow Neon
  ];

  static const List<String> playerNames = [
    'Cyan',
    'Red',
    'Lime',
    'Yellow',
  ];

  static Color colorFor(int playerId) =>
      playerColors[playerId % playerColors.length];

  static String nameFor(int playerId) =>
      playerNames[playerId % playerNames.length];
}

/// Screen hosting the 9x6 Chain Reaction game with [ChainReactionCubit].
class ChainReactionScreen extends StatelessWidget {
  const ChainReactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChainReactionCubit(
        highScoreRepository: context.read<HighScoreRepository>(),
      ),
      child: const _ChainReactionView(),
    );
  }
}

class _ChainReactionView extends StatelessWidget {
  const _ChainReactionView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text(
          'Chain Reaction',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 22),
        ),
        actions: [
          BlocBuilder<ChainReactionCubit, ChainReactionState>(
            buildWhen: (prev, curr) => prev.playerCount != curr.playerCount,
            builder: (context, state) {
              return PopupMenuButton<int>(
                initialValue: state.playerCount,
                tooltip: 'Players',
                color: const Color(0xFF161616),
                onSelected: (count) => context
                    .read<ChainReactionCubit>()
                    .startNewGame(playerCount: count),
                itemBuilder: (context) => [
                  for (final count in [2, 3, 4])
                    PopupMenuItem(
                      value: count,
                      child: Text(
                        '$count Players',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${state.playerCount}P',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () =>
                  context.read<ChainReactionCubit>().startNewGame(),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('New'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: const Color(0xFF00F5FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: BlocBuilder<ChainReactionCubit, ChainReactionState>(
                builder: (context, state) {
                  final activeColor = NeonPalette.colorFor(state.currentPlayer);
                  final activeName = NeonPalette.nameFor(state.currentPlayer);

                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _TurnBanner(
                              playerName: activeName,
                              playerColor: activeColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _NeonScoreBox(
                            label: 'SCORE',
                            value: state.score,
                            accent: activeColor,
                          ),
                          const SizedBox(width: 8),
                          _NeonScoreBox(
                            label: 'BEST',
                            value: state.bestScore,
                            accent: const Color(0xFFFFE600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: ChainReactionEngine.cols /
                                ChainReactionEngine.rows,
                            child: Stack(
                              children: [
                                _ChainReactionGrid(
                                  board: state.board,
                                  gridColor: activeColor,
                                  explodedIndices: state.explodedIndices,
                                  transfers: state.lastTransfers,
                                  moveId: state.moveId,
                                ),
                                if (state.isGameOver)
                                  _WinnerOverlay(
                                    winnerName:
                                        NeonPalette.nameFor(state.winnerId!),
                                    winnerColor:
                                        NeonPalette.colorFor(state.winnerId!),
                                    score: state.score,
                                    onPlayAgain: () => context
                                        .read<ChainReactionCubit>()
                                        .startNewGame(),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TurnBanner extends StatelessWidget {
  const _TurnBanner({
    required this.playerName,
    required this.playerColor,
  });

  final String playerName;
  final Color playerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF101010),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: playerColor.withValues(alpha: 0.7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: playerColor.withValues(alpha: 0.25),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: playerColor,
              boxShadow: [
                BoxShadow(
                  color: playerColor,
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              "$playerName's Turn",
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: playerColor,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonScoreBox extends StatelessWidget {
  const _NeonScoreBox({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final int value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF101010),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          Text(
            '$value',
            style: TextStyle(
              color: accent,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChainReactionGrid extends StatelessWidget {
  const _ChainReactionGrid({
    required this.board,
    required this.gridColor,
    required this.explodedIndices,
    required this.transfers,
    required this.moveId,
  });

  final List<ChainCell> board;
  final Color gridColor;
  final Set<int> explodedIndices;
  final List<ChainOrbTransfer> transfers;
  final int moveId;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: gridColor.withValues(alpha: 0.7),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: gridColor.withValues(alpha: 0.2),
            blurRadius: 14,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellWidth = constraints.maxWidth / ChainReactionEngine.cols;
            final cellHeight =
                constraints.maxHeight / ChainReactionEngine.rows;

            return Stack(
              children: [
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ChainReactionEngine.cellCount,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: ChainReactionEngine.cols,
                  ),
                  itemBuilder: (context, index) {
                    final cell = board[index];
                    final critical = ChainReactionEngine.criticalMass(index);
                    final isUnstable =
                        !cell.isEmpty && cell.orbCount == critical - 1;
                    final justExploded = explodedIndices.contains(index);

                    return GestureDetector(
                      onTap: () =>
                          context.read<ChainReactionCubit>().playCell(index),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF070707),
                          border: Border.all(
                            color: gridColor.withValues(alpha: 0.28),
                            width: 0.75,
                          ),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (justExploded)
                              _ExplosionRipple(
                                color: gridColor,
                                moveId: moveId,
                              ),
                            if (!cell.isEmpty)
                              _OrbCluster(
                                orbCount: cell.orbCount,
                                color: NeonPalette.colorFor(cell.owner!),
                                isUnstable: isUnstable,
                                moveId: moveId,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (transfers.isNotEmpty)
                  IgnorePointer(
                    child: _FlyingOrbsLayer(
                      transfers: transfers,
                      moveId: moveId,
                      cellWidth: cellWidth,
                      cellHeight: cellHeight,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FlyingOrbsLayer extends StatefulWidget {
  const _FlyingOrbsLayer({
    required this.transfers,
    required this.moveId,
    required this.cellWidth,
    required this.cellHeight,
  });

  final List<ChainOrbTransfer> transfers;
  final int moveId;
  final double cellWidth;
  final double cellHeight;

  @override
  State<_FlyingOrbsLayer> createState() => _FlyingOrbsLayerState();
}

class _FlyingOrbsLayerState extends State<_FlyingOrbsLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant _FlyingOrbsLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.moveId != oldWidget.moveId) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _cellCenter(int index) {
    final row = index ~/ ChainReactionEngine.cols;
    final col = index % ChainReactionEngine.cols;
    return Offset(
      (col + 0.5) * widget.cellWidth,
      (row + 0.5) * widget.cellHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final orbSize = widget.cellWidth * 0.34;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isCompleted) {
          return const SizedBox.shrink();
        }
        final t = Curves.easeOutCubic.transform(_controller.value);
        final opacity = (1.0 - (t * 0.85)).clamp(0.0, 1.0);

        return Stack(
          children: [
            for (final transfer in widget.transfers)
              Positioned(
                left: Offset.lerp(
                      _cellCenter(transfer.fromIndex),
                      _cellCenter(transfer.toIndex),
                      t,
                    )!
                        .dx -
                    orbSize / 2,
                top: Offset.lerp(
                      _cellCenter(transfer.fromIndex),
                      _cellCenter(transfer.toIndex),
                      t,
                    )!
                        .dy -
                    orbSize / 2,
                child: Opacity(
                  opacity: opacity,
                  child: _NeonOrb(
                    size: orbSize,
                    color: NeonPalette.colorFor(transfer.playerId),
                    glow: true,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ExplosionRipple extends StatefulWidget {
  const _ExplosionRipple({
    required this.color,
    required this.moveId,
  });

  final Color color;
  final int moveId;

  @override
  State<_ExplosionRipple> createState() => _ExplosionRippleState();
}

class _ExplosionRippleState extends State<_ExplosionRipple>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant _ExplosionRipple oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.moveId != oldWidget.moveId) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_controller.value);
        return Opacity(
          opacity: (1.0 - t).clamp(0.0, 1.0),
          child: Transform.scale(
            scale: 0.4 + t * 0.9,
            child: Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.color,
                  width: 2.5 * (1.0 - t) + 0.5,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrbCluster extends StatefulWidget {
  const _OrbCluster({
    required this.orbCount,
    required this.color,
    required this.isUnstable,
    required this.moveId,
  });

  final int orbCount;
  final Color color;
  final bool isUnstable;
  final int moveId;

  @override
  State<_OrbCluster> createState() => _OrbClusterState();
}

class _OrbClusterState extends State<_OrbCluster>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _popController;
  late final AnimationController _colorController;
  late final Animation<double> _popAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.isUnstable ? 1800 : 4500),
    )..repeat();

    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _popAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.65, end: 1.28)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.28, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
    ]).animate(_popController);

    _colorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _colorAnimation = AlwaysStoppedAnimation<Color?>(widget.color);

    _popController.forward();
  }

  @override
  void didUpdateWidget(covariant _OrbCluster oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isUnstable != oldWidget.isUnstable) {
      _rotationController.duration =
          Duration(milliseconds: widget.isUnstable ? 1800 : 4500);
      _rotationController.repeat();
    }

    final colorChanged = widget.color != oldWidget.color;
    final countChanged = widget.orbCount != oldWidget.orbCount;

    if (colorChanged) {
      _colorAnimation = ColorTween(
        begin: oldWidget.color,
        end: widget.color,
      ).animate(
        CurvedAnimation(parent: _colorController, curve: Curves.easeInOut),
      );
      _colorController.forward(from: 0);
    }

    if (colorChanged || countChanged) {
      _popController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _popController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _popAnimation,
      child: RotationTransition(
        turns: _rotationController,
        child: AnimatedBuilder(
          animation: _colorController,
          builder: (context, _) {
            final activeColor = _colorAnimation.value ?? widget.color;
            final isMorphing = _colorController.isAnimating;

            return LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.maxWidth;
                final orbSize =
                    widget.orbCount == 1 ? size * 0.42 : size * 0.34;
                final glow = widget.isUnstable || isMorphing;

                if (widget.orbCount == 1) {
                  return Center(
                    child: _NeonOrb(
                      size: orbSize,
                      color: activeColor,
                      glow: glow,
                    ),
                  );
                }

                if (widget.orbCount == 2) {
                  return Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _NeonOrb(
                          size: orbSize,
                          color: activeColor,
                          glow: glow,
                        ),
                        SizedBox(width: size * 0.04),
                        _NeonOrb(
                          size: orbSize,
                          color: activeColor,
                          glow: glow,
                        ),
                      ],
                    ),
                  );
                }

                // 3 or more orbs arranged in a compact rotating cluster.
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _NeonOrb(
                        size: orbSize,
                        color: activeColor,
                        glow: glow,
                      ),
                      SizedBox(height: size * 0.02),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _NeonOrb(
                            size: orbSize,
                            color: activeColor,
                            glow: glow,
                          ),
                          SizedBox(width: size * 0.04),
                          _NeonOrb(
                            size: orbSize,
                            color: activeColor,
                            glow: glow,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _NeonOrb extends StatelessWidget {
  const _NeonOrb({
    required this.size,
    required this.color,
    required this.glow,
  });

  final double size;
  final Color color;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: [
            Colors.white,
            color,
            color.withValues(alpha: 0.75),
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: glow ? 0.95 : 0.65),
            blurRadius: glow ? 12 : 7,
            spreadRadius: glow ? 2 : 0.5,
          ),
        ],
      ),
    );
  }
}

class _WinnerOverlay extends StatelessWidget {
  const _WinnerOverlay({
    required this.winnerName,
    required this.winnerColor,
    required this.score,
    required this.onPlayAgain,
  });

  final String winnerName;
  final Color winnerColor;
  final int score;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: winnerColor, width: 2),
      ),
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$winnerName Wins!',
            style: TextStyle(
              color: winnerColor,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              shadows: [
                Shadow(color: winnerColor, blurRadius: 16),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Score: $score',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onPlayAgain,
            style: ElevatedButton.styleFrom(
              backgroundColor: winnerColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
            child: const Text(
              'Play Again',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
