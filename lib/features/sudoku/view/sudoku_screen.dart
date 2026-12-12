import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multi_game/core/ads/rewarded_ad_service.dart';
import 'package:multi_game/core/storage/high_score_repository.dart';
import 'package:multi_game/features/sudoku/cubit/sudoku_cubit.dart';
import 'package:multi_game/features/sudoku/cubit/sudoku_state.dart';
import 'package:multi_game/features/sudoku/logic/sudoku_engine.dart';
import 'package:multi_game/features/sudoku/models/sudoku_difficulty.dart';

/// Screen hosting the 9x9 Sudoku game with [SudokuCubit].
class SudokuScreen extends StatelessWidget {
  const SudokuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SudokuCubit(
        highScoreRepository: context.read<HighScoreRepository>(),
      ),
      child: const _SudokuView(),
    );
  }
}

class _SudokuView extends StatefulWidget {
  const _SudokuView();

  @override
  State<_SudokuView> createState() => _SudokuViewState();
}

class _SudokuViewState extends State<_SudokuView> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final cubit = context.read<SudokuCubit>();
    final label = event.logicalKey.keyLabel;
    final digit = int.tryParse(label);
    if (digit != null && digit >= 1 && digit <= 9) {
      cubit.enterDigit(digit);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace ||
        event.logicalKey == LogicalKeyboardKey.delete) {
      cubit.eraseCell();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: const Color(0xFF1E293B),
          title: const Text(
            'Sudoku',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24),
          ),
          actions: [
            BlocBuilder<SudokuCubit, SudokuState>(
              buildWhen: (prev, curr) => prev.difficulty != curr.difficulty,
              builder: (context, state) {
                return PopupMenuButton<SudokuDifficulty>(
                  initialValue: state.difficulty,
                  color: Colors.white,
                  tooltip: 'Difficulty',
                  onSelected: (difficulty) => context
                      .read<SudokuCubit>()
                      .startNewGame(difficulty: difficulty),
                  itemBuilder: (context) => [
                    for (final diff in SudokuDifficulty.values)
                      PopupMenuItem(
                        value: diff,
                        child: Text(
                          diff.label,
                          style: const TextStyle(color: Color(0xFF1E293B)),
                        ),
                      ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.difficulty.label,
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: Color(0xFF1E293B),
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
                onPressed: () => context.read<SudokuCubit>().startNewGame(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('New'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: const Color(0xFF1D4ED8),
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
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: BlocBuilder<SudokuCubit, SudokuState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _InfoChip(
                                label: 'LEVEL',
                                value: '${state.level}',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _InfoChip(
                                label: 'MISTAKES',
                                value:
                                    '${state.mistakes}/${state.maxMistakes}',
                                highlight: state.mistakes > 0,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _InfoChip(
                                label: 'SCORE',
                                value: '${state.score}',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _InfoChip(
                                label: 'BEST',
                                value: '${state.bestScore}',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Stack(
                                children: [
                                  _SudokuBoard(state: state),
                                  if (state.isWon)
                                    _SudokuOverlay(
                                      title: 'Level ${state.level} Complete!',
                                      subtitle: state.level % 7 == 0
                                          ? 'Score: ${state.score} • Harder tier next!'
                                          : 'Score: ${state.score}',
                                      backgroundColor:
                                          const Color(0xEB15803D),
                                      textColor: Colors.white,
                                      buttonColor: const Color(0xFF1E293B),
                                      buttonLabel: 'Next Level',
                                      onPressed: () => context
                                          .read<SudokuCubit>()
                                          .nextLevel(),
                                    )
                                  else if (state.isGameOver)
                                    _SudokuOverlay(
                                      title: 'Game Over',
                                      subtitle:
                                          '3 mistakes on Level ${state.level}. Score: ${state.score}\nWatch an ad to reset lives & keep your board!',
                                      backgroundColor:
                                          const Color(0xF5F1F5F9),
                                      textColor: const Color(0xFF1E293B),
                                      buttonColor: const Color(0xFF1D4ED8),
                                      buttonLabel: 'Watch Ad • Reset Lives',
                                      onPressed: () async {
                                        final cubit =
                                            context.read<SudokuCubit>();
                                        final earned = await RewardedAdService
                                            .showRewardedAd(
                                          context,
                                          rewardLabel:
                                              'Reset lives & keep Level ${state.level} board',
                                        );
                                        if (earned) {
                                          cubit.reviveResetMistakes();
                                        }
                                      },
                                      secondaryButtonLabel: 'Try Again',
                                      onSecondaryPressed: () => context
                                          .read<SudokuCubit>()
                                          .startNewGame(),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ActionControls(isNotesMode: state.isNotesMode),
                        const SizedBox(height: 8),
                        const _NumberPad(),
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFFEE2E2) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight ? const Color(0xFFEF4444) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: highlight
                  ? const Color(0xFFB91C1C)
                  : const Color(0xFF64748B),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: highlight
                  ? const Color(0xFF991B1B)
                  : const Color(0xFF0F172A),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SudokuBoard extends StatelessWidget {
  const _SudokuBoard({required this.state});

  final SudokuState state;

  @override
  Widget build(BuildContext context) {
    final selected = state.selectedIndex;
    final selectedRow =
        selected != null ? selected ~/ SudokuEngine.gridSize : null;
    final selectedCol =
        selected != null ? selected % SudokuEngine.gridSize : null;
    final selectedBoxRow =
        selectedRow != null ? selectedRow ~/ SudokuEngine.boxSize : null;
    final selectedBoxCol =
        selectedCol != null ? selectedCol ~/ SudokuEngine.boxSize : null;
    final selectedValue =
        selected != null && state.board[selected] != 0
            ? state.board[selected]
            : null;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF334155), width: 2.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellSize = constraints.maxWidth / SudokuEngine.gridSize;
            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: SudokuEngine.cellCount,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: SudokuEngine.gridSize,
              ),
              itemBuilder: (context, index) {
                final row = index ~/ SudokuEngine.gridSize;
                final col = index % SudokuEngine.gridSize;
                final value = state.board[index];
                final isGiven = state.isGiven(index);
                final isSelected = index == selected;
                final isError = index == state.errorCellIndex;
                final isPeer = selected != null &&
                    (row == selectedRow ||
                        col == selectedCol ||
                        (row ~/ SudokuEngine.boxSize == selectedBoxRow &&
                            col ~/ SudokuEngine.boxSize == selectedBoxCol));
                final isSameValue =
                    selectedValue != null && value == selectedValue;

                Color bgColor = Colors.white;
                if (isError) {
                  bgColor = const Color(0xFFFEE2E2);
                } else if (isSelected) {
                  bgColor = const Color(0xFFBFDBFE);
                } else if (isSameValue) {
                  bgColor = const Color(0xFFDBEAFE);
                } else if (isPeer) {
                  bgColor = const Color(0xFFF1F5F9);
                }

                final cellNotes = state.notes[index];

                return GestureDetector(
                  onTap: () => context.read<SudokuCubit>().selectCell(index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border(
                        top: BorderSide(
                          color: row % 3 == 0 && row != 0
                              ? const Color(0xFF334155)
                              : const Color(0xFFCBD5E1),
                          width: row % 3 == 0 && row != 0 ? 2.0 : 0.6,
                        ),
                        left: BorderSide(
                          color: col % 3 == 0 && col != 0
                              ? const Color(0xFF334155)
                              : const Color(0xFFCBD5E1),
                          width: col % 3 == 0 && col != 0 ? 2.0 : 0.6,
                        ),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: value != 0
                        ? Text(
                            '$value',
                            style: TextStyle(
                              fontSize: cellSize * 0.52,
                              fontWeight:
                                  isGiven ? FontWeight.w800 : FontWeight.w600,
                              color: isError
                                  ? const Color(0xFFDC2626)
                                  : isGiven
                                      ? const Color(0xFF0F172A)
                                      : const Color(0xFF1D4ED8),
                            ),
                          )
                        : (cellNotes != null && cellNotes.isNotEmpty)
                            ? _CellNotesGrid(
                                notes: cellNotes,
                                cellSize: cellSize,
                              )
                            : null,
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

class _CellNotesGrid extends StatelessWidget {
  const _CellNotesGrid({
    required this.notes,
    required this.cellSize,
  });

  final Set<int> notes;
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(1.5),
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        children: [
          for (var d = 1; d <= 9; d++)
            Center(
              child: Text(
                notes.contains(d) ? '$d' : '',
                style: TextStyle(
                  fontSize: cellSize * 0.22,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                  height: 1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionControls extends StatelessWidget {
  const _ActionControls({required this.isNotesMode});

  final bool isNotesMode;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => context.read<SudokuCubit>().toggleNotesMode(),
          icon: Icon(
            isNotesMode ? Icons.edit_rounded : Icons.edit_outlined,
            size: 18,
          ),
          label: Text(isNotesMode ? 'Notes: ON' : 'Notes: OFF'),
          style: OutlinedButton.styleFrom(
            foregroundColor:
                isNotesMode ? Colors.white : const Color(0xFF1E293B),
            backgroundColor:
                isNotesMode ? const Color(0xFF1D4ED8) : const Color(0xFFF8FAFC),
            side: BorderSide(
              color: isNotesMode
                  ? const Color(0xFF1D4ED8)
                  : const Color(0xFFCBD5E1),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => context.read<SudokuCubit>().eraseCell(),
          icon: const Icon(Icons.backspace_outlined, size: 18),
          label: const Text('Erase'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF1E293B),
            backgroundColor: const Color(0xFFF8FAFC),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: () async {
            final cubit = context.read<SudokuCubit>();
            final earned = await RewardedAdService.showRewardedAd(
              context,
              rewardLabel: 'Reveal 1 cell hint',
            );
            if (earned) {
              await cubit.applyHint();
            }
          },
          icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
          label: const Text('Hint (Ad)'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFB45309),
            backgroundColor: const Color(0xFFFFFBEB),
            side: const BorderSide(color: Color(0xFFF59E0B)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }
}

class _NumberPad extends StatelessWidget {
  const _NumberPad();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var digit = 1; digit <= 9; digit++) ...[
          if (digit > 1) const SizedBox(width: 4),
          Expanded(
            child: AspectRatio(
              aspectRatio: 0.85,
              child: Material(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.read<SudokuCubit>().enterDigit(digit),
                  child: Center(
                    child: Text(
                      '$digit',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SudokuOverlay extends StatelessWidget {
  const _SudokuOverlay({
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.textColor,
    required this.buttonColor,
    required this.buttonLabel,
    required this.onPressed,
    this.secondaryButtonLabel,
    this.onSecondaryPressed,
  });

  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color textColor;
  final Color buttonColor;
  final String buttonLabel;
  final VoidCallback onPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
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
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
            child: Text(
              buttonLabel,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          if (secondaryButtonLabel != null && onSecondaryPressed != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onSecondaryPressed,
              style: TextButton.styleFrom(foregroundColor: textColor),
              child: Text(
                secondaryButtonLabel!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
