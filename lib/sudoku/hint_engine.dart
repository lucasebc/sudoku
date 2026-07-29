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

  const HintPlacement({
    required this.row,
    required this.col,
    required this.value,
    required this.technique,
    required this.unit,
  });
}

/// Uses [SudokuSolver] to expose the next logical move as a hint.
class HintEngine {
  final SudokuSolver _solver;

  HintEngine({SudokuSolver? solver}) : _solver = solver ?? SudokuSolver();

  /// Returns the next logical step (preferably a placement).
  TechniqueStep? nextHint(List<List<int>> puzzle) => _solver.nextHint(puzzle);

  /// Next digit placement with metadata for a localized explanation.
  HintPlacement? nextPlacement(List<List<int>> puzzle) {
    final step = _solver.nextHint(puzzle);
    if (step == null) return null;
    if (step.row != null && step.col != null && step.value != null) {
      final unit = _unitFor(step);
      return HintPlacement(
        row: step.row!,
        col: step.col!,
        value: step.value!,
        technique: step.technique,
        unit: unit,
      );
    }
    return null;
  }

  HintUnit _unitFor(TechniqueStep step) {
    switch (step.unitContext) {
      case TechniqueUnitContext.row:
        return HintUnit.row;
      case TechniqueUnitContext.column:
        return HintUnit.column;
      case TechniqueUnitContext.box:
        return HintUnit.box;
      case TechniqueUnitContext.cell:
        return HintUnit.cell;
      case TechniqueUnitContext.unknown:
        final raw = step.description.toLowerCase();
        if (raw.contains('row')) return HintUnit.row;
        if (raw.contains('column') || raw.contains('col ')) {
          return HintUnit.column;
        }
        if (raw.contains('box')) return HintUnit.box;
        return HintUnit.cell;
    }
  }
}
