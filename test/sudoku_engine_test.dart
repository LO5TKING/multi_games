import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:multi_game/features/sudoku/logic/sudoku_engine.dart';

void main() {
  group('SudokuEngine', () {
    test('isValidPlacement enforces row, column, and 3x3 box constraints', () {
      final board = List<int>.filled(81, 0);
      board[0] = 5; // row 0, col 0, box 0

      // Same row
      expect(SudokuEngine.isValidPlacement(board, 0, 4, 5), isFalse);
      // Same column
      expect(SudokuEngine.isValidPlacement(board, 7, 0, 5), isFalse);
      // Same 3x3 box
      expect(SudokuEngine.isValidPlacement(board, 2, 2, 5), isFalse);
      // Different row, col, and box
      expect(SudokuEngine.isValidPlacement(board, 3, 3, 5), isTrue);
    });

    test('generatePuzzle creates 22-35 clues with a unique solution', () {
      final puzzle = SudokuEngine.generatePuzzle(Random(42), targetClues: 30);

      final clueCount = puzzle.initialBoard.where((v) => v != 0).length;
      expect(clueCount, inInclusiveRange(22, 35));
      expect(SudokuEngine.isSolved(puzzle.solution), isTrue);
      expect(SudokuEngine.countSolutions(puzzle.initialBoard, limit: 2), 1);
    });

    test('isSolved returns false if any cell is empty or duplicated', () {
      final puzzle = SudokuEngine.generatePuzzle(Random(7), targetClues: 32);
      expect(SudokuEngine.isSolved(puzzle.initialBoard), isFalse);

      final broken = List<int>.from(puzzle.solution);
      broken[0] = broken[1]; // duplicate in row 0
      expect(SudokuEngine.isSolved(broken), isFalse);
    });

    test('recursive generator creates dynamic unique puzzles across seeds', () {
      final puzzleA = SudokuEngine.generatePuzzle(Random(11), targetClues: 24);
      final puzzleB = SudokuEngine.generatePuzzle(Random(22), targetClues: 24);

      expect(puzzleA.initialBoard, isNot(equals(puzzleB.initialBoard)));
      expect(SudokuEngine.countSolutions(puzzleA.initialBoard, limit: 2), 1);
      expect(SudokuEngine.countSolutions(puzzleB.initialBoard, limit: 2), 1);
    });
  });
}
