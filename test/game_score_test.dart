import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/models/difficulty.dart';
import 'package:sudoku/models/game_score.dart';
import 'package:sudoku/models/sudoku_board.dart';

void main() {
  group('GameScore', () {
    test('combo multiplier bands', () {
      expect(GameScore.comboMultiplier(1), 1.0);
      expect(GameScore.comboMultiplier(5), 1.2);
      expect(GameScore.comboMultiplier(10), 1.5);
      expect(GameScore.comboMultiplier(20), 2.0);
      expect(GameScore.comboMultiplier(40), 3.0);
    });

    test('mistakes reduce future gains and reset combo', () {
      final score = GameScore();
      expect(score.errorOnus, 1.0);
      score.registerMistake();
      expect(score.combo, 0);
      expect(score.errorOnus, closeTo(0.9, 1e-9));
      for (var i = 0; i < 20; i++) {
        score.registerMistake();
      }
      expect(score.errorOnus, 0.1);
    });

    test('awards base points for a correct fill', () {
      final board = SudokuBoard.generateWithClues(40);
      // Find an empty editable cell and fill with solution.
      late int row;
      late int col;
      outer:
      for (var r = 0; r < 9; r++) {
        for (var c = 0; c < 9; c++) {
          if (board.isEditable(r, c)) {
            row = r;
            col = c;
            break outer;
          }
        }
      }

      final score = GameScore();
      board.setCell(row, col, board.solution[row][col]);
      final award = score.registerCorrect(
        row: row,
        col: col,
        board: board,
        difficulty: Difficulty.easy,
      );

      expect(award, isNotNull);
      expect(award!.points, greaterThanOrEqualTo(100));
      expect(score.score, award.points);
      expect(score.combo, 1);
    });

    test('score only increases and does not double-award same cell', () {
      final board = SudokuBoard.generateWithClues(40);
      late int row;
      late int col;
      outer:
      for (var r = 0; r < 9; r++) {
        for (var c = 0; c < 9; c++) {
          if (board.isEditable(r, c)) {
            row = r;
            col = c;
            break outer;
          }
        }
      }

      final score = GameScore();
      board.setCell(row, col, board.solution[row][col]);
      final first = score.registerCorrect(
        row: row,
        col: col,
        board: board,
        difficulty: Difficulty.easy,
      );
      final second = score.registerCorrect(
        row: row,
        col: col,
        board: board,
        difficulty: Difficulty.easy,
      );

      expect(first, isNotNull);
      expect(second, isNull);
      expect(score.score, first!.points);
    });
  });
}
