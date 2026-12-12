import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/ads/rewarded_ad_service.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/game_2048/cubit/game_2048_cubit.dart';
import 'package:multi_game/features/game_2048/cubit/game_2048_state.dart';
import 'package:multi_game/features/game_2048/logic/game_2048_engine.dart';
import 'package:multi_game/features/game_2048/models/move_direction.dart';
import 'package:multi_game/features/game_2048/view/tile_colors.dart';

/// Screen hosting the 2048 game with [Game2048Cubit].
class Game2048Screen extends StatelessWidget {
  const Game2048Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => Game2048Cubit(
        highScoreRepository: context.read<HighScoreRepository>(),
      ),
      child: const _Game2048View(),
    );
  }
}

class _Game2048View extends StatefulWidget {
  const _Game2048View();

  @override
  State<_Game2048View> createState() => _Game2048ViewState();
}

class _Game2048ViewState extends State<_Game2048View> {
  static const double _swipeThreshold = 24.0;
  Offset _dragDelta = Offset.zero;
  bool _moveTriggeredForPan = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handlePanStart(DragStartDetails details) {
    _dragDelta = Offset.zero;
    _moveTriggeredForPan = false;
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (_moveTriggeredForPan) {
      return;
    }
    _dragDelta += details.delta;
    if (_dragDelta.distance < _swipeThreshold) {
      return;
    }

    _moveTriggeredForPan = true;
    final direction = _directionFromDelta(_dragDelta);
    context.read<Game2048Cubit>().move(direction);
  }

  MoveDirection _directionFromDelta(Offset delta) {
    if (delta.dx.abs() >= delta.dy.abs()) {
      return delta.dx > 0 ? MoveDirection.right : MoveDirection.left;
    }
    return delta.dy > 0 ? MoveDirection.down : MoveDirection.up;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final cubit = context.read<Game2048Cubit>();
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.keyW:
        cubit.move(MoveDirection.up);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.keyS:
        cubit.move(MoveDirection.down);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.keyA:
        cubit.move(MoveDirection.left);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.keyD:
        cubit.move(MoveDirection.right);
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8EF),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: const Color(0xFF776E65),
          title: const Text(
            '2048',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 26,
            ),
          ),
          actions: [
            BlocBuilder<Game2048Cubit, Game2048State>(
              buildWhen: (prev, curr) =>
                  prev.canUndo != curr.canUndo || prev.canRedo != curr.canRedo,
              builder: (context, state) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Undo',
                      onPressed: state.canUndo
                          ? () => context.read<Game2048Cubit>().undo()
                          : null,
                      icon: const Icon(Icons.undo_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: const Color(0xFFF9F6F2),
                        backgroundColor: const Color(0xFF8F7A66),
                        disabledForegroundColor:
                            const Color(0xFF8F7A66).withValues(alpha: 0.4),
                        disabledBackgroundColor:
                            const Color(0xFFBBADA0).withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Redo',
                      onPressed: state.canRedo
                          ? () => context.read<Game2048Cubit>().redo()
                          : null,
                      icon: const Icon(Icons.redo_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: const Color(0xFFF9F6F2),
                        backgroundColor: const Color(0xFF8F7A66),
                        disabledForegroundColor:
                            const Color(0xFF8F7A66).withValues(alpha: 0.4),
                        disabledBackgroundColor:
                            const Color(0xFFBBADA0).withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: () => context.read<Game2048Cubit>().startNewGame(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('New Game'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFF9F6F2),
                  backgroundColor: const Color(0xFF8F7A66),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: BlocBuilder<Game2048Cubit, Game2048State>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _ScoreBadge(
                                label: 'SCORE',
                                value: state.score,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ScoreBadge(
                                label: 'BEST',
                                value: state.bestScore,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Swipe to slide tiles. Merge matching numbers to reach 2048!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF776E65),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: Center(
                            child: GestureDetector(
                              onPanStart: _handlePanStart,
                              onPanUpdate: _handlePanUpdate,
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: Stack(
                                  children: [
                                    _BoardGrid(
                                      board: state.board,
                                      mergedIndices: state.mergedIndices,
                                      spawnedIndex: state.lastSpawnedIndex,
                                      moveId: state.moveId,
                                    ),
                                    if (state.showWinOverlay)
                                      _StatusOverlay(
                                        title: 'You Win!',
                                        subtitle:
                                            'You reached 2048 with a score of ${state.score}.',
                                        backgroundColor:
                                            const Color(0xCCEDC22E),
                                        textColor: Colors.white,
                                        primaryActionLabel: 'Keep Playing',
                                        onPrimaryAction: () => context
                                            .read<Game2048Cubit>()
                                            .continueAfterWin(),
                                        secondaryActionLabel: 'New Game',
                                        onSecondaryAction: () => context
                                            .read<Game2048Cubit>()
                                            .startNewGame(),
                                      )
                                    else if (state.isGameOver)
                                      _StatusOverlay(
                                        title: 'Game Over',
                                        subtitle: state.canRevive
                                            ? 'Final Score: ${state.score}\nWatch an ad to continue 5 moves back (keep your score!)'
                                            : 'Final Score: ${state.score}',
                                        backgroundColor:
                                            const Color(0xE6EEE4DA),
                                        textColor: const Color(0xFF776E65),
                                        primaryActionLabel: state.canRevive
                                            ? 'Watch Ad • 5 Moves Back'
                                            : 'Try Again',
                                        onPrimaryAction: () async {
                                          if (!state.canRevive) {
                                            context
                                                .read<Game2048Cubit>()
                                                .startNewGame();
                                            return;
                                          }
                                          final cubit =
                                              context.read<Game2048Cubit>();
                                          final earned =
                                              await RewardedAdService
                                                  .showRewardedAd(
                                            context,
                                            rewardLabel:
                                                'Rewind 5 moves & keep score ${state.score}',
                                          );
                                          if (earned) {
                                            cubit.reviveFiveMovesBack();
                                          }
                                        },
                                        secondaryActionLabel: state.canRevive
                                            ? 'Try Again'
                                            : null,
                                        onSecondaryAction: state.canRevive
                                            ? () => context
                                                .read<Game2048Cubit>()
                                                .startNewGame()
                                            : null,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFBBADA0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFEEE4DA),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BoardGrid extends StatelessWidget {
  const _BoardGrid({
    required this.board,
    required this.mergedIndices,
    required this.spawnedIndex,
    required this.moveId,
  });

  final List<int> board;
  final Set<int> mergedIndices;
  final int? spawnedIndex;
  final int moveId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: TileColors.boardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 10.0;
          final tileSize =
              (constraints.maxWidth - spacing * (Game2048Engine.gridSize - 1)) /
                  Game2048Engine.gridSize;

          return GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            itemCount: Game2048Engine.cellCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: Game2048Engine.gridSize,
              mainAxisSpacing: spacing,
              crossAxisSpacing: spacing,
            ),
            itemBuilder: (context, index) {
              final value = board[index];
              return _AnimatedTile(
                value: value,
                tileSize: tileSize,
                isMerged: mergedIndices.contains(index),
                isSpawned: spawnedIndex == index,
                moveId: moveId,
              );
            },
          );
        },
      ),
    );
  }
}

class _AnimatedTile extends StatefulWidget {
  const _AnimatedTile({
    required this.value,
    required this.tileSize,
    required this.isMerged,
    required this.isSpawned,
    required this.moveId,
  });

  final int value;
  final double tileSize;
  final bool isMerged;
  final bool isSpawned;
  final int moveId;

  @override
  State<_AnimatedTile> createState() => _AnimatedTileState();
}

class _AnimatedTileState extends State<_AnimatedTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _scaleAnimation;

  static final Animatable<double> _mergeTween = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(begin: 1.0, end: 1.2)
          .chain(CurveTween(curve: Curves.easeOut)),
      weight: 50,
    ),
    TweenSequenceItem(
      tween: Tween<double>(begin: 1.2, end: 1.0)
          .chain(CurveTween(curve: Curves.easeInOut)),
      weight: 50,
    ),
  ]);

  static final Animatable<double> _spawnTween = Tween<double>(
    begin: 0.5,
    end: 1.0,
  ).chain(CurveTween(curve: Curves.easeOutBack));

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scaleAnimation = const AlwaysStoppedAnimation(1.0);
  }

  @override
  void didUpdateWidget(covariant _AnimatedTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.moveId != oldWidget.moveId && widget.value != 0) {
      if (widget.isMerged) {
        _scaleAnimation = _controller.drive(_mergeTween);
        _controller.forward(from: 0);
      } else if (widget.isSpawned) {
        _scaleAnimation = _controller.drive(_spawnTween);
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: TileColors.backgroundFor(widget.value),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: widget.value == 0
            ? null
            : Text(
                '${widget.value}',
                style: TextStyle(
                  color: TileColors.textColorFor(widget.value),
                  fontSize: TileColors.fontSizeFor(
                    widget.value,
                    widget.tileSize,
                  ),
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    );
  }
}

class _StatusOverlay extends StatelessWidget {
  const _StatusOverlay({
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.textColor,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color textColor;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton(
                onPressed: onPrimaryAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8F7A66),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: Text(primaryActionLabel),
              ),
              if (secondaryActionLabel != null && onSecondaryAction != null)
                OutlinedButton(
                  onPressed: onSecondaryAction,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: textColor,
                    side: BorderSide(color: textColor, width: 1.5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  child: Text(secondaryActionLabel!),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
