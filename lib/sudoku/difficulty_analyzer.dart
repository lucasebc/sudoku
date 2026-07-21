import '../models/difficulty.dart';
import 'grid_utils.dart';
import 'solving_technique.dart';
import 'statistics.dart';
import 'sudoku_solver.dart';

/// Computes score and difficulty band for a puzzle.
class DifficultyAnalyzer {
  final SudokuSolver _solver;

  DifficultyAnalyzer({SudokuSolver? solver}) : _solver = solver ?? SudokuSolver();

  PuzzleStatistics analyze(
    List<List<int>> puzzle, {
    bool allowSearch = true,
  }) {
    final clues = GridUtils.clueCount(puzzle);
    final result = _solver.analyze(puzzle, allowSearch: allowSearch);

    final counts = <SolvingTechnique, int>{};
    for (final step in result.steps) {
      counts[step.technique] = (counts[step.technique] ?? 0) + 1;
    }

    final techniqueScore = result.steps.fold<int>(
      0,
      (sum, step) => sum + step.technique.weight,
    );

    final clueScore = _clueBonus(clues);
    final depth = _logicalDepth(counts);
    final branching = _branchingScore(puzzle, result);
    final complexityScore =
        depth * 5 + branching + (result.searchDepth * 40);

    final finalScore = techniqueScore + clueScore + complexityScore;

    return PuzzleStatistics(
      techniqueCounts: counts,
      techniqueScore: techniqueScore,
      clueScore: clueScore,
      complexityScore: complexityScore,
      finalScore: finalScore,
      clueCount: clues,
      logicalDepth: depth,
      requiredSearch: result.requiredSearch,
    );
  }

  Difficulty classify(PuzzleStatistics stats) =>
      Difficulty.fromScore(stats.finalScore);

  int _clueBonus(int clues) {
    if (clues >= 36) return 0;
    if (clues >= 32) return 5;
    if (clues >= 28) return 10;
    if (clues >= 24) return 20;
    if (clues >= 20) return 35;
    if (clues >= 17) return 50;
    return 50;
  }

  int _logicalDepth(Map<SolvingTechnique, int> counts) {
    var depth = 0;
    for (final technique in SolvingTechnique.values) {
      if ((counts[technique] ?? 0) > 0) {
        depth = technique.index + 1;
      }
    }
    return depth;
  }

  /// Rough branching estimate from average candidates on empty cells.
  int _branchingScore(List<List<int>> puzzle, SolveResult result) {
    if (result.requiredSearch) return 40;
    final candidates = GridUtils.buildCandidates(puzzle);
    var total = 0;
    var empties = 0;
    for (var r = 0; r < GridUtils.size; r++) {
      for (var c = 0; c < GridUtils.size; c++) {
        if (puzzle[r][c] != 0) continue;
        empties++;
        total += candidates[r][c].length;
      }
    }
    if (empties == 0) return 0;
    final avg = total / empties;
    if (avg >= 3.5) return 0;
    if (avg >= 2.5) return 15;
    return 40;
  }
}
