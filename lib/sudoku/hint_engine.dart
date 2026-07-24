import 'solving_technique.dart';
import 'sudoku_solver.dart';

/// Which house makes a hidden-single (or similar) hint meaningful.
enum HintUnit { row, column, box, cell }

/// A digit placement suggested as a hint.
class HintPlacement {
  final int row;
  final int col;
  final int value;
  final SolvingTechnique technique;
  final HintUnit unit;
  final String description;

  const HintPlacement({
    required this.row,
    required this.col,
    required this.value,
    required this.technique,
    required this.unit,
    required this.description,
  });
}

/// Uses [SudokuSolver] to expose the next logical move as a hint.
class HintEngine {
  final SudokuSolver _solver;

  HintEngine({SudokuSolver? solver}) : _solver = solver ?? SudokuSolver();

  /// Returns the next logical step (preferably a placement).
  TechniqueStep? nextHint(List<List<int>> puzzle) => _solver.nextHint(puzzle);

  /// Next digit placement with a clear player-facing explanation.
  HintPlacement? nextPlacement(List<List<int>> puzzle) {
    final grid = [
      for (final row in puzzle) [...row],
    ];
    for (var i = 0; i < 40; i++) {
      final step = _solver.nextHint(grid);
      if (step == null) return null;
      if (step.row != null && step.col != null && step.value != null) {
        final unit = _unitFor(step);
        return HintPlacement(
          row: step.row!,
          col: step.col!,
          value: step.value!,
          technique: step.technique,
          unit: unit,
          description: _explain(
            technique: step.technique,
            row: step.row!,
            col: step.col!,
            value: step.value!,
            unit: unit,
            raw: step.description,
          ),
        );
      }
    }
    return null;
  }

  HintUnit _unitFor(TechniqueStep step) {
    final raw = step.description.toLowerCase();
    if (raw.contains('row')) return HintUnit.row;
    if (raw.contains('column') || raw.contains('col ')) return HintUnit.column;
    if (raw.contains('box')) return HintUnit.box;
    if (step.technique == SolvingTechnique.nakedSingle) return HintUnit.cell;
    return HintUnit.cell;
  }

  String _explain({
    required SolvingTechnique technique,
    required int row,
    required int col,
    required int value,
    required HintUnit unit,
    required String raw,
  }) {
    final r = row + 1;
    final c = col + 1;
    final cell = 'row $r, column $c';

    return switch (technique) {
      SolvingTechnique.nakedSingle =>
        'Looking at $cell: every other digit is already ruled out by '
            'the row, column or box. The only possibility left is $value.',
      SolvingTechnique.hiddenSingle => switch (unit) {
          HintUnit.row =>
            'In row $r, the digit $value can fit in only one empty cell '
                '($cell). So that cell must be $value.',
          HintUnit.column =>
            'In column $c, the digit $value can fit in only one empty cell '
                '($cell). So that cell must be $value.',
          HintUnit.box =>
            'In this 3×3 box, the digit $value can fit in only one empty cell '
                '($cell). So that cell must be $value.',
          HintUnit.cell =>
            'The digit $value has only one possible place here ($cell).',
        },
      SolvingTechnique.nakedPair =>
        'A naked pair elsewhere forces $value into $cell.',
      SolvingTechnique.hiddenPair =>
        'A hidden pair reduces the options so $cell must be $value.',
      SolvingTechnique.pointingPair =>
        'A pointing pair in a box eliminates other options, leaving $value '
            'at $cell.',
      SolvingTechnique.claimingPair =>
        'A claiming pair in a line eliminates other options, leaving $value '
            'at $cell.',
      SolvingTechnique.nakedTriple =>
        'A naked triple clears candidates so $cell must be $value.',
      SolvingTechnique.hiddenTriple =>
        'A hidden triple clears candidates so $cell must be $value.',
      SolvingTechnique.xWing =>
        'An X-Wing pattern on this digit leaves $value only at $cell.',
      SolvingTechnique.swordfish =>
        'A Swordfish pattern on this digit leaves $value only at $cell.',
      SolvingTechnique.xyWing =>
        'An XY-Wing elimination leaves $value as the only option at $cell.',
      SolvingTechnique.xyChain =>
        'An XY-Chain elimination leaves $value as the only option at $cell.',
      SolvingTechnique.coloring =>
        'Coloring logic eliminates the other candidates, so $cell is $value.',
      SolvingTechnique.aic =>
        'An alternating inference chain leaves $value at $cell.',
    };
  }
}
