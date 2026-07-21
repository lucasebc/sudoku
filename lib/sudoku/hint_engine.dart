import 'solving_technique.dart';
import 'sudoku_solver.dart';

/// Uses [SudokuSolver] to expose the next logical move as a hint.
class HintEngine {
  final SudokuSolver _solver;

  HintEngine({SudokuSolver? solver}) : _solver = solver ?? SudokuSolver();

  /// Returns the next logical step (preferably a placement).
  TechniqueStep? nextHint(List<List<int>> puzzle) => _solver.nextHint(puzzle);

  /// Convenience: next digit placement only.
  ({int row, int col, int value, SolvingTechnique technique})? nextPlacement(
    List<List<int>> puzzle,
  ) {
    final grid = [
      for (final row in puzzle) [...row],
    ];
    // Ask solver repeatedly until a placement shows up or nothing left.
    for (var i = 0; i < 40; i++) {
      final step = _solver.nextHint(grid);
      if (step == null) return null;
      if (step.row != null && step.col != null && step.value != null) {
        return (
          row: step.row!,
          col: step.col!,
          value: step.value!,
          technique: step.technique,
        );
      }
    }
    return null;
  }
}
