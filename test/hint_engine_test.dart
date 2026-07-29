import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/sudoku/hint_engine.dart';

void main() {
  group('HintEngine', () {
    test('returns null when no logical placement is available', () {
      final emptyPuzzle = List.generate(9, (_) => List.filled(9, 0));

      final hint = HintEngine().nextPlacement(emptyPuzzle);

      expect(hint, isNull);
    });

    test('returns a concrete naked-single placement with unit context', () {
      final puzzle = <List<int>>[
        [0, 3, 4, 6, 7, 8, 9, 1, 2],
        [6, 7, 2, 1, 9, 5, 3, 4, 8],
        [1, 9, 8, 3, 4, 2, 5, 6, 7],
        [8, 5, 9, 7, 6, 1, 4, 2, 3],
        [4, 2, 6, 8, 5, 3, 7, 9, 1],
        [7, 1, 3, 9, 2, 4, 8, 5, 6],
        [9, 6, 1, 5, 3, 7, 2, 8, 4],
        [2, 8, 7, 4, 1, 9, 6, 3, 5],
        [3, 4, 5, 2, 8, 6, 1, 7, 9],
      ];

      final hint = HintEngine().nextPlacement(puzzle);

      expect(hint, isNotNull);
      expect(hint!.row, 0);
      expect(hint.col, 0);
      expect(hint.value, 5);
      expect(hint.unit, HintUnit.cell);
    });
  });
}
