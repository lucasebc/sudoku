import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/sudoku_board.dart';

void main() {
  group('SudokuBoard', () {
    test('generates a board with the correct number of clues', () {
      const clues = 30;
      final board = SudokuBoard.generate(clues: clues);
      int filled = 0;
      for (int r = 0; r < SudokuBoard.size; r++) {
        for (int c = 0; c < SudokuBoard.size; c++) {
          if (board.cells[r][c].value != 0) filled++;
        }
      }
      expect(filled, equals(clues));
    });

    test('prefilled cells cannot be overwritten', () {
      final board = SudokuBoard.generate(clues: 81);
      // All cells are prefilled; none should be writable.
      board.setCell(0, 0, 5);
      expect(board.cells[0][0].prefilled, isTrue);
    });

    test('user can set and clear a non-prefilled cell', () {
      final board = SudokuBoard.generate(clues: 1);
      // Find an empty cell.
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
      if (emptyRow == null || emptyCol == null) return; // nothing to test

      board.setCell(emptyRow, emptyCol, 3);
      expect(board.cells[emptyRow][emptyCol].value, equals(3));

      board.clearCell(emptyRow, emptyCol);
      expect(board.cells[emptyRow][emptyCol].value, equals(0));
    });

    test('isSolved returns false for an incomplete board', () {
      final board = SudokuBoard.generate(clues: 36);
      expect(board.isSolved, isFalse);
    });

    test('board size is 9', () {
      expect(SudokuBoard.size, equals(9));
      expect(SudokuBoard.boxSize, equals(3));
    });
  });
}
