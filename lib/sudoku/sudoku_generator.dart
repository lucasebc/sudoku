import 'dart:math';

import '../models/difficulty.dart';
import 'difficulty_analyzer.dart';
import 'grid_utils.dart';
import 'statistics.dart';
import 'sudoku_solver.dart';

/// A generated puzzle with its solution and difficulty analysis.
class GeneratedPuzzle {
  final List<List<int>> puzzle;
  final List<List<int>> solution;
  final PuzzleStatistics statistics;
  final Difficulty difficulty;

  const GeneratedPuzzle({
    required this.puzzle,
    required this.solution,
    required this.statistics,
    required this.difficulty,
  });
}

/// Creates Sudoku puzzles aimed at a target [Difficulty] band.
class SudokuGenerator {
  final SudokuSolver _solver;
  final DifficultyAnalyzer _analyzer;
  final Random _rng;

  SudokuGenerator({
    SudokuSolver? solver,
    DifficultyAnalyzer? analyzer,
    Random? rng,
  })  : _solver = solver ?? SudokuSolver(),
        _rng = rng ?? Random(),
        _analyzer = analyzer ??
            DifficultyAnalyzer(solver: solver ?? SudokuSolver());

  /// Generates a puzzle whose analyzed score matches [difficulty] when possible.
  ///
  /// Kept intentionally lightweight: dig once to the clue band with uniqueness
  /// checks, analyze a few candidates, return the best match.
  GeneratedPuzzle generate(Difficulty difficulty, {int maxAttempts = 6}) {
    GeneratedPuzzle? best;
    var bestDistance = 1 << 30;
    final targetClues = difficulty.clues;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final solution = _generateSolution();
      final puzzle = _carvePuzzle(solution, targetClues: targetClues);
      if (!_solver.hasUniqueSolution(puzzle)) continue;

      final stats = _analyzer.analyze(puzzle, allowSearch: false);
      final candidate = GeneratedPuzzle(
        puzzle: puzzle,
        solution: solution,
        statistics: stats,
        difficulty: Difficulty.fromScore(stats.finalScore),
      );

      final distance = _scoreDistance(stats.finalScore, difficulty);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = candidate;
      }
      if (distance == 0) return candidate;
    }

    return best ?? _fallback(difficulty);
  }

  int _scoreDistance(int score, Difficulty difficulty) {
    if (difficulty.containsScore(score)) return 0;
    if (score < difficulty.minScore) return difficulty.minScore - score;
    final max = difficulty.maxScore;
    if (max == null) return 0;
    return score - max;
  }

  GeneratedPuzzle _fallback(Difficulty difficulty) {
    final solution = _generateSolution();
    final puzzle = _carvePuzzle(solution, targetClues: difficulty.clues);
    // Ensure uniqueness even if dig restored many cells.
    if (!_solver.hasUniqueSolution(puzzle)) {
      // Put back random clues until unique (should already be unique from dig).
      return GeneratedPuzzle(
        puzzle: GridUtils.copy(solution),
        solution: solution,
        statistics: PuzzleStatistics.empty(),
        difficulty: difficulty,
      );
    }
    final stats = _analyzer.analyze(puzzle, allowSearch: false);
    return GeneratedPuzzle(
      puzzle: puzzle,
      solution: solution,
      statistics: stats,
      difficulty: difficulty,
    );
  }

  List<List<int>> _generateSolution() {
    final grid = GridUtils.empty();
    _fillGrid(grid);
    return grid;
  }

  bool _fillGrid(List<List<int>> grid) {
    for (var row = 0; row < GridUtils.size; row++) {
      for (var col = 0; col < GridUtils.size; col++) {
        if (grid[row][col] != 0) continue;
        final numbers = List.generate(GridUtils.size, (i) => i + 1)
          ..shuffle(_rng);
        for (final num in numbers) {
          if (!GridUtils.isValidPlacement(grid, row, col, num)) continue;
          grid[row][col] = num;
          if (_fillGrid(grid)) return true;
          grid[row][col] = 0;
        }
        return false;
      }
    }
    return true;
  }

  /// Digs cells down to about [targetClues] while keeping a unique solution.
  List<List<int>> _carvePuzzle(
    List<List<int>> solution, {
    required int targetClues,
  }) {
    final puzzle = GridUtils.copy(solution);
    final positions = [
      for (var r = 0; r < GridUtils.size; r++)
        for (var c = 0; c < GridUtils.size; c++) (r, c),
    ]..shuffle(_rng);

    for (final (r, c) in positions) {
      if (GridUtils.clueCount(puzzle) <= targetClues) break;
      final backup = puzzle[r][c];
      puzzle[r][c] = 0;
      if (!_solver.hasUniqueSolution(puzzle)) {
        puzzle[r][c] = backup;
      }
    }

    return puzzle;
  }
}

/// Top-level entry for [compute] / isolates.
GeneratedPuzzle generatePuzzleForDifficulty(Difficulty difficulty) {
  return SudokuGenerator().generate(difficulty);
}
