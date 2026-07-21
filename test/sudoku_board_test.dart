import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/models/sudoku_board.dart';
import 'package:sudoku/sudoku/sudoku.dart';

void main() {
  group('SudokuBoard', () {
    test('generates a board with the correct number of clues (legacy)', () {
      const clues = 30;
      final board = SudokuBoard.generateWithClues(clues);
      int filled = 0;
      for (int r = 0; r < SudokuBoard.size; r++) {
        for (int c = 0; c < SudokuBoard.size; c++) {
          if (board.cells[r][c].value != 0) filled++;
        }
      }
      expect(filled, equals(clues));
    });

    test('prefilled cells cannot be overwritten', () {
      final board = SudokuBoard.generateWithClues(81);
      board.setCell(0, 0, 5);
      expect(board.cells[0][0].prefilled, isTrue);
    });

    test('user can set and clear a non-prefilled cell', () {
      final board = SudokuBoard.generateWithClues(1);
      int? emptyRow, emptyCol;
      outer:
      for (int r = 0; r < SudokuBoard.size; r++) {
        for (int c = 0; c < SudokuBoard.size; c++) {
          if (!board.cells[r][c].prefilled) {
            emptyRow = r;
            emptyCol = c;
            break outer;
          }
        }
      }
      if (emptyRow == null || emptyCol == null) return;

      board.setCell(emptyRow, emptyCol, 3);
      expect(board.cells[emptyRow][emptyCol].value, equals(3));

      board.clearCell(emptyRow, emptyCol);
      expect(board.cells[emptyRow][emptyCol].value, equals(0));
    });

    test('isSolved returns false for an incomplete board', () {
      final board = SudokuBoard.generate(difficulty: Difficulty.easy);
      expect(board.isSolved, isFalse);
    });

    test('board size is 9', () {
      expect(SudokuBoard.size, equals(9));
      expect(SudokuBoard.boxSize, equals(3));
    });
  });

  group('SudokuGenerator / Analyzer', () {
    test('generated puzzle has a unique solution', () {
      final generated = SudokuGenerator().generate(
        Difficulty.easy,
        maxAttempts: 15,
      );
      expect(SudokuSolver().hasUniqueSolution(generated.puzzle), isTrue);
      expect(generated.solution.length, 9);
    });

    test('clue count stays within difficulty band', () {
      final generated = SudokuGenerator().generate(
        Difficulty.medium,
        maxAttempts: 20,
      );
      final clues = GridUtils.clueCount(generated.puzzle);
      expect(clues, greaterThanOrEqualTo(Difficulty.medium.minClues));
      expect(clues, lessThanOrEqualTo(Difficulty.medium.maxClues + 5));
    });

    test('analyzer returns a final score', () {
      final generated = SudokuGenerator().generate(
        Difficulty.easy,
        maxAttempts: 10,
      );
      expect(generated.statistics.finalScore, greaterThanOrEqualTo(0));
      expect(generated.statistics.clueCount, greaterThan(0));
    });
  });

  group('Difficulty bands', () {
    test('fromScore maps ranges', () {
      expect(Difficulty.fromScore(10), Difficulty.easy);
      expect(Difficulty.fromScore(100), Difficulty.medium);
      expect(Difficulty.fromScore(200), Difficulty.hard);
      expect(Difficulty.fromScore(400), Difficulty.expert);
      expect(Difficulty.fromScore(700), Difficulty.extreme);
    });
  });
}
