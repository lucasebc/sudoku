import 'grid_utils.dart';
import 'solving_technique.dart';

/// Result of a logical solve / analysis pass.
class SolveResult {
  final List<List<int>> grid;
  final List<TechniqueStep> steps;
  final bool solved;
  final bool requiredSearch;
  final int searchDepth;

  const SolveResult({
    required this.grid,
    required this.steps,
    required this.solved,
    this.requiredSearch = false,
    this.searchDepth = 0,
  });
}

/// Resolves Sudoku grids, enforces uniqueness and records solving techniques.
class SudokuSolver {
  /// Counts solutions up to [limit] (use 2 to test uniqueness).
  int countSolutions(List<List<int>> puzzle, {int limit = 2}) {
    final grid = GridUtils.copy(puzzle);
    var count = 0;

    bool search() {
      for (var row = 0; row < GridUtils.size; row++) {
        for (var col = 0; col < GridUtils.size; col++) {
          if (grid[row][col] != 0) continue;
          for (var num = 1; num <= GridUtils.size; num++) {
            if (!GridUtils.isValidPlacement(grid, row, col, num)) continue;
            grid[row][col] = num;
            if (search()) {
              if (count >= limit) return true;
            }
            grid[row][col] = 0;
          }
          return false;
        }
      }
      count++;
      return count >= limit;
    }

    search();
    return count;
  }

  bool hasUniqueSolution(List<List<int>> puzzle) =>
      countSolutions(puzzle, limit: 2) == 1;

  /// Fills [puzzle] completely via backtracking. Returns null if impossible.
  List<List<int>>? solveCompletely(List<List<int>> puzzle) {
    final grid = GridUtils.copy(puzzle);

    bool search() {
      int? bestRow;
      int? bestCol;
      Set<int>? bestCandidates;

      for (var row = 0; row < GridUtils.size; row++) {
        for (var col = 0; col < GridUtils.size; col++) {
          if (grid[row][col] != 0) continue;
          final candidates = GridUtils.candidatesFor(grid, row, col);
          if (candidates.isEmpty) return false;
          if (bestCandidates == null ||
              candidates.length < bestCandidates.length) {
            bestRow = row;
            bestCol = col;
            bestCandidates = candidates;
            if (candidates.length == 1) break;
          }
        }
      }

      if (bestRow == null) return true;

      for (final num in bestCandidates!) {
        if (!GridUtils.isValidPlacement(grid, bestRow, bestCol!, num)) {
          continue;
        }
        grid[bestRow][bestCol!] = num;
        if (search()) return true;
        grid[bestRow][bestCol!] = 0;
      }
      return false;
    }

    return search() ? grid : null;
  }

  /// Solves using logical techniques first; optionally falls back to search.
  SolveResult analyze(
    List<List<int>> puzzle, {
    bool allowSearch = true,
    int maxSearchSteps = 2,
  }) {
    final grid = GridUtils.copy(puzzle);
    final candidates = GridUtils.buildCandidates(grid);
    final steps = <TechniqueStep>[];
    var requiredSearch = false;
    var searchDepth = 0;

    while (!GridUtils.isComplete(grid)) {
      final step = _nextLogicalStep(grid, candidates);
      if (step != null) {
        steps.add(step.record);
        if (step.placement != null) {
          final (r, c, v) = step.placement!;
          GridUtils.place(grid, candidates, r, c, v);
        }
        continue;
      }

      if (!allowSearch || searchDepth >= maxSearchSteps) break;

      requiredSearch = true;
      final dig = _searchOneCell(grid, candidates);
      if (dig == null) break;
      searchDepth++;
      steps.add(
        TechniqueStep(
          technique: SolvingTechnique.aic,
          row: dig.$1,
          col: dig.$2,
          value: dig.$3,
          description: 'Search / advanced inference',
          unitContext: TechniqueUnitContext.unknown,
        ),
      );
      GridUtils.place(grid, candidates, dig.$1, dig.$2, dig.$3);
    }

    return SolveResult(
      grid: grid,
      steps: steps,
      solved: GridUtils.isComplete(grid),
      requiredSearch: requiredSearch,
      searchDepth: searchDepth,
    );
  }

  /// Next logical placement, if any.
  TechniqueStep? nextHint(List<List<int>> puzzle) {
    final grid = GridUtils.copy(puzzle);
    final candidates = GridUtils.buildCandidates(grid);
    final step = _nextLogicalStep(grid, candidates);
    if (step == null) return null;
    if (step.placement == null) {
      // Elimination-only step: keep applying until a placement appears.
      var guard = 0;
      var current = step;
      while (current.placement == null && guard < 50) {
        guard++;
        // Re-run after eliminations already applied on candidates.
        final again = _nextLogicalStep(grid, candidates);
        if (again == null) return current.record;
        current = again;
        if (again.placement != null) return again.record;
      }
      return current.record;
    }
    return step.record;
  }

  _LogicStep? _nextLogicalStep(
    List<List<int>> grid,
    List<List<Set<int>>> candidates,
  ) {
    return _nakedSingle(grid, candidates) ??
        _hiddenSingle(grid, candidates) ??
        _nakedPair(candidates) ??
        _hiddenPair(candidates) ??
        _pointingPair(candidates) ??
        _claimingPair(candidates) ??
        _nakedTriple(candidates) ??
        _hiddenTriple(candidates) ??
        _xWing(candidates) ??
        _swordfish(candidates) ??
        _xyWing(candidates);
  }

  (int, int, int)? _searchOneCell(
    List<List<int>> grid,
    List<List<Set<int>>> candidates,
  ) {
    int? bestR;
    int? bestC;
    Set<int>? best;

    for (var r = 0; r < GridUtils.size; r++) {
      for (var c = 0; c < GridUtils.size; c++) {
        if (grid[r][c] != 0) continue;
        final opts = candidates[r][c];
        if (opts.isEmpty) return null;
        if (best == null || opts.length < best.length) {
          bestR = r;
          bestC = c;
          best = {...opts};
        }
      }
    }
    if (bestR == null || best == null || best.isEmpty) return null;

    for (final value in best) {
      final trial = GridUtils.copy(grid);
      trial[bestR][bestC!] = value;
      if (solveCompletely(trial) != null) {
        return (bestR, bestC, value);
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Techniques
  // ---------------------------------------------------------------------------

  _LogicStep? _nakedSingle(
    List<List<int>> grid,
    List<List<Set<int>>> candidates,
  ) {
    for (var r = 0; r < GridUtils.size; r++) {
      for (var c = 0; c < GridUtils.size; c++) {
        if (grid[r][c] != 0) continue;
        if (candidates[r][c].length == 1) {
          final value = candidates[r][c].first;
          return _LogicStep(
            record: TechniqueStep(
              technique: SolvingTechnique.nakedSingle,
              row: r,
              col: c,
              value: value,
              description: 'Naked single at ($r,$c) = $value',
              unitContext: TechniqueUnitContext.cell,
            ),
            placement: (r, c, value),
          );
        }
      }
    }
    return null;
  }

  _LogicStep? _hiddenSingle(
    List<List<int>> grid,
    List<List<Set<int>>> candidates,
  ) {
    // Rows
    for (var r = 0; r < GridUtils.size; r++) {
      for (var digit = 1; digit <= GridUtils.size; digit++) {
        final cells = <int>[];
        for (var c = 0; c < GridUtils.size; c++) {
          if (grid[r][c] == 0 && candidates[r][c].contains(digit)) {
            cells.add(c);
          }
        }
        if (cells.length == 1) {
          final c = cells.first;
          return _LogicStep(
            record: TechniqueStep(
              technique: SolvingTechnique.hiddenSingle,
              row: r,
              col: c,
              value: digit,
              description: 'Hidden single $digit in row $r',
              unitContext: TechniqueUnitContext.row,
            ),
            placement: (r, c, digit),
          );
        }
      }
    }
    // Columns
    for (var c = 0; c < GridUtils.size; c++) {
      for (var digit = 1; digit <= GridUtils.size; digit++) {
        final cells = <int>[];
        for (var r = 0; r < GridUtils.size; r++) {
          if (grid[r][c] == 0 && candidates[r][c].contains(digit)) {
            cells.add(r);
          }
        }
        if (cells.length == 1) {
          final r = cells.first;
          return _LogicStep(
            record: TechniqueStep(
              technique: SolvingTechnique.hiddenSingle,
              row: r,
              col: c,
              value: digit,
              description: 'Hidden single $digit in column $c',
              unitContext: TechniqueUnitContext.column,
            ),
            placement: (r, c, digit),
          );
        }
      }
    }
    // Boxes
    for (var box = 0; box < GridUtils.size; box++) {
      final br = (box ~/ 3) * 3;
      final bc = (box % 3) * 3;
      for (var digit = 1; digit <= GridUtils.size; digit++) {
        final cells = <(int, int)>[];
        for (var r = br; r < br + 3; r++) {
          for (var c = bc; c < bc + 3; c++) {
            if (grid[r][c] == 0 && candidates[r][c].contains(digit)) {
              cells.add((r, c));
            }
          }
        }
        if (cells.length == 1) {
          final (r, c) = cells.first;
          return _LogicStep(
            record: TechniqueStep(
              technique: SolvingTechnique.hiddenSingle,
              row: r,
              col: c,
              value: digit,
              description: 'Hidden single $digit in box $box',
              unitContext: TechniqueUnitContext.box,
            ),
            placement: (r, c, digit),
          );
        }
      }
    }
    return null;
  }

  _LogicStep? _nakedPair(List<List<Set<int>>> candidates) {
    for (final unit in _allUnits()) {
      final pairCells = <(int, int, Set<int>)>[];
      for (final (r, c) in unit) {
        if (candidates[r][c].length == 2) {
          pairCells.add((r, c, {...candidates[r][c]}));
        }
      }
      for (var i = 0; i < pairCells.length; i++) {
        for (var j = i + 1; j < pairCells.length; j++) {
          final a = pairCells[i];
          final b = pairCells[j];
          if (!_setEquals(a.$3, b.$3)) continue;
          var changed = false;
          for (final (r, c) in unit) {
            if ((r == a.$1 && c == a.$2) || (r == b.$1 && c == b.$2)) continue;
            final before = candidates[r][c].length;
            candidates[r][c].removeAll(a.$3);
            if (candidates[r][c].length != before) changed = true;
          }
          if (changed) {
            return _LogicStep(
              record: TechniqueStep(
                technique: SolvingTechnique.nakedPair,
                description: 'Naked pair ${a.$3}',
              ),
            );
          }
        }
      }
    }
    return null;
  }

  _LogicStep? _hiddenPair(List<List<Set<int>>> candidates) {
    for (final unit in _allUnits()) {
      for (var d1 = 1; d1 <= GridUtils.size; d1++) {
        for (var d2 = d1 + 1; d2 <= GridUtils.size; d2++) {
          final cells = <(int, int)>[];
          for (final (r, c) in unit) {
            final cand = candidates[r][c];
            if (cand.contains(d1) || cand.contains(d2)) {
              cells.add((r, c));
            }
          }
          if (cells.length != 2) continue;
          final bothHave = cells.every(
            (p) =>
                candidates[p.$1][p.$2].contains(d1) &&
                candidates[p.$1][p.$2].contains(d2),
          );
          if (!bothHave) continue;

          var changed = false;
          for (final (r, c) in cells) {
            final keep = {d1, d2};
            final before = candidates[r][c].length;
            candidates[r][c].removeWhere((n) => !keep.contains(n));
            if (candidates[r][c].length != before) changed = true;
          }
          if (changed) {
            return _LogicStep(
              record: TechniqueStep(
                technique: SolvingTechnique.hiddenPair,
                description: 'Hidden pair {$d1,$d2}',
              ),
            );
          }
        }
      }
    }
    return null;
  }

  _LogicStep? _pointingPair(List<List<Set<int>>> candidates) {
    for (var box = 0; box < GridUtils.size; box++) {
      final br = (box ~/ 3) * 3;
      final bc = (box % 3) * 3;
      for (var digit = 1; digit <= GridUtils.size; digit++) {
        final positions = <(int, int)>[];
        for (var r = br; r < br + 3; r++) {
          for (var c = bc; c < bc + 3; c++) {
            if (candidates[r][c].contains(digit)) positions.add((r, c));
          }
        }
        if (positions.length < 2) continue;

        final sameRow = positions.every((p) => p.$1 == positions.first.$1);
        final sameCol = positions.every((p) => p.$2 == positions.first.$2);
        if (!sameRow && !sameCol) continue;

        var changed = false;
        if (sameRow) {
          final row = positions.first.$1;
          for (var c = 0; c < GridUtils.size; c++) {
            if (c >= bc && c < bc + 3) continue;
            if (candidates[row][c].remove(digit)) changed = true;
          }
        } else {
          final col = positions.first.$2;
          for (var r = 0; r < GridUtils.size; r++) {
            if (r >= br && r < br + 3) continue;
            if (candidates[r][col].remove(digit)) changed = true;
          }
        }
        if (changed) {
          return _LogicStep(
            record: TechniqueStep(
              technique: SolvingTechnique.pointingPair,
              description: 'Pointing pair $digit in box $box',
            ),
          );
        }
      }
    }
    return null;
  }

  _LogicStep? _claimingPair(List<List<Set<int>>> candidates) {
    // Rows: digit confined to one box → remove from rest of box
    for (var row = 0; row < GridUtils.size; row++) {
      for (var digit = 1; digit <= GridUtils.size; digit++) {
        final cols = <int>[];
        for (var c = 0; c < GridUtils.size; c++) {
          if (candidates[row][c].contains(digit)) cols.add(c);
        }
        if (cols.length < 2) continue;
        final boxCol = cols.first ~/ 3;
        if (!cols.every((c) => c ~/ 3 == boxCol)) continue;
        final br = (row ~/ 3) * 3;
        final bc = boxCol * 3;
        var changed = false;
        for (var r = br; r < br + 3; r++) {
          if (r == row) continue;
          for (var c = bc; c < bc + 3; c++) {
            if (candidates[r][c].remove(digit)) changed = true;
          }
        }
        if (changed) {
          return _LogicStep(
            record: TechniqueStep(
              technique: SolvingTechnique.claimingPair,
              description: 'Claiming pair $digit in row $row',
            ),
          );
        }
      }
    }
    // Columns
    for (var col = 0; col < GridUtils.size; col++) {
      for (var digit = 1; digit <= GridUtils.size; digit++) {
        final rows = <int>[];
        for (var r = 0; r < GridUtils.size; r++) {
          if (candidates[r][col].contains(digit)) rows.add(r);
        }
        if (rows.length < 2) continue;
        final boxRow = rows.first ~/ 3;
        if (!rows.every((r) => r ~/ 3 == boxRow)) continue;
        final br = boxRow * 3;
        final bc = (col ~/ 3) * 3;
        var changed = false;
        for (var r = br; r < br + 3; r++) {
          for (var c = bc; c < bc + 3; c++) {
            if (c == col) continue;
            if (candidates[r][c].remove(digit)) changed = true;
          }
        }
        if (changed) {
          return _LogicStep(
            record: TechniqueStep(
              technique: SolvingTechnique.claimingPair,
              description: 'Claiming pair $digit in column $col',
            ),
          );
        }
      }
    }
    return null;
  }

  _LogicStep? _nakedTriple(List<List<Set<int>>> candidates) {
    for (final unit in _allUnits()) {
      final cells = [
        for (final (r, c) in unit)
          if (candidates[r][c].length >= 2 && candidates[r][c].length <= 3)
            (r, c, {...candidates[r][c]}),
      ];
      for (var i = 0; i < cells.length; i++) {
        for (var j = i + 1; j < cells.length; j++) {
          for (var k = j + 1; k < cells.length; k++) {
            final union = {...cells[i].$3, ...cells[j].$3, ...cells[k].$3};
            if (union.length != 3) continue;
            var changed = false;
            final tripleCells = {
              (cells[i].$1, cells[i].$2),
              (cells[j].$1, cells[j].$2),
              (cells[k].$1, cells[k].$2),
            };
            for (final (r, c) in unit) {
              if (tripleCells.contains((r, c))) continue;
              final before = candidates[r][c].length;
              candidates[r][c].removeAll(union);
              if (candidates[r][c].length != before) changed = true;
            }
            if (changed) {
              return _LogicStep(
                record: TechniqueStep(
                  technique: SolvingTechnique.nakedTriple,
                  description: 'Naked triple $union',
                ),
              );
            }
          }
        }
      }
    }
    return null;
  }

  _LogicStep? _hiddenTriple(List<List<Set<int>>> candidates) {
    for (final unit in _allUnits()) {
      for (var d1 = 1; d1 <= GridUtils.size; d1++) {
        for (var d2 = d1 + 1; d2 <= GridUtils.size; d2++) {
          for (var d3 = d2 + 1; d3 <= GridUtils.size; d3++) {
            final digits = {d1, d2, d3};
            final cells = <(int, int)>[];
            for (final (r, c) in unit) {
              if (candidates[r][c].intersection(digits).isNotEmpty) {
                cells.add((r, c));
              }
            }
            if (cells.length != 3) continue;
            var changed = false;
            for (final (r, c) in cells) {
              final before = candidates[r][c].length;
              candidates[r][c].removeWhere((n) => !digits.contains(n));
              if (candidates[r][c].length != before) changed = true;
            }
            if (changed) {
              return _LogicStep(
                record: TechniqueStep(
                  technique: SolvingTechnique.hiddenTriple,
                  description: 'Hidden triple $digits',
                ),
              );
            }
          }
        }
      }
    }
    return null;
  }

  _LogicStep? _xWing(List<List<Set<int>>> candidates) {
    // Row-based X-Wing
    for (var digit = 1; digit <= GridUtils.size; digit++) {
      final rows = <int, List<int>>{};
      for (var r = 0; r < GridUtils.size; r++) {
        final cols = <int>[];
        for (var c = 0; c < GridUtils.size; c++) {
          if (candidates[r][c].contains(digit)) cols.add(c);
        }
        if (cols.length == 2) rows[r] = cols;
      }
      final keys = rows.keys.toList();
      for (var i = 0; i < keys.length; i++) {
        for (var j = i + 1; j < keys.length; j++) {
          final r1 = keys[i];
          final r2 = keys[j];
          if (!_listEquals(rows[r1]!, rows[r2]!)) continue;
          final c1 = rows[r1]![0];
          final c2 = rows[r1]![1];
          var changed = false;
          for (var r = 0; r < GridUtils.size; r++) {
            if (r == r1 || r == r2) continue;
            if (candidates[r][c1].remove(digit)) changed = true;
            if (candidates[r][c2].remove(digit)) changed = true;
          }
          if (changed) {
            return _LogicStep(
              record: TechniqueStep(
                technique: SolvingTechnique.xWing,
                description: 'X-Wing on $digit',
              ),
            );
          }
        }
      }
    }
    // Column-based X-Wing
    for (var digit = 1; digit <= GridUtils.size; digit++) {
      final cols = <int, List<int>>{};
      for (var c = 0; c < GridUtils.size; c++) {
        final rows = <int>[];
        for (var r = 0; r < GridUtils.size; r++) {
          if (candidates[r][c].contains(digit)) rows.add(r);
        }
        if (rows.length == 2) cols[c] = rows;
      }
      final keys = cols.keys.toList();
      for (var i = 0; i < keys.length; i++) {
        for (var j = i + 1; j < keys.length; j++) {
          final c1 = keys[i];
          final c2 = keys[j];
          if (!_listEquals(cols[c1]!, cols[c2]!)) continue;
          final r1 = cols[c1]![0];
          final r2 = cols[c1]![1];
          var changed = false;
          for (var c = 0; c < GridUtils.size; c++) {
            if (c == c1 || c == c2) continue;
            if (candidates[r1][c].remove(digit)) changed = true;
            if (candidates[r2][c].remove(digit)) changed = true;
          }
          if (changed) {
            return _LogicStep(
              record: TechniqueStep(
                technique: SolvingTechnique.xWing,
                description: 'X-Wing on $digit',
              ),
            );
          }
        }
      }
    }
    return null;
  }

  _LogicStep? _swordfish(List<List<Set<int>>> candidates) {
    for (var digit = 1; digit <= GridUtils.size; digit++) {
      final rows = <int, List<int>>{};
      for (var r = 0; r < GridUtils.size; r++) {
        final cols = <int>[];
        for (var c = 0; c < GridUtils.size; c++) {
          if (candidates[r][c].contains(digit)) cols.add(c);
        }
        if (cols.length >= 2 && cols.length <= 3) rows[r] = cols;
      }
      final keys = rows.keys.toList();
      for (var i = 0; i < keys.length; i++) {
        for (var j = i + 1; j < keys.length; j++) {
          for (var k = j + 1; k < keys.length; k++) {
            final union = {
              ...rows[keys[i]]!,
              ...rows[keys[j]]!,
              ...rows[keys[k]]!,
            };
            if (union.length != 3) continue;
            final rowSet = {keys[i], keys[j], keys[k]};
            var changed = false;
            for (final c in union) {
              for (var r = 0; r < GridUtils.size; r++) {
                if (rowSet.contains(r)) continue;
                if (candidates[r][c].remove(digit)) changed = true;
              }
            }
            if (changed) {
              return _LogicStep(
                record: TechniqueStep(
                  technique: SolvingTechnique.swordfish,
                  description: 'Swordfish on $digit',
                ),
              );
            }
          }
        }
      }
    }
    return null;
  }

  _LogicStep? _xyWing(List<List<Set<int>>> candidates) {
    final bivalue = <(int, int, int, int)>[];
    for (var r = 0; r < GridUtils.size; r++) {
      for (var c = 0; c < GridUtils.size; c++) {
        if (candidates[r][c].length == 2) {
          final list = candidates[r][c].toList()..sort();
          bivalue.add((r, c, list[0], list[1]));
        }
      }
    }

    for (var i = 0; i < bivalue.length; i++) {
      final pivot = bivalue[i];
      for (var j = 0; j < bivalue.length; j++) {
        if (i == j) continue;
        final wing1 = bivalue[j];
        if (!_sees(pivot.$1, pivot.$2, wing1.$1, wing1.$2)) continue;
        for (var k = 0; k < bivalue.length; k++) {
          if (k == i || k == j) continue;
          final wing2 = bivalue[k];
          if (!_sees(pivot.$1, pivot.$2, wing2.$1, wing2.$2)) continue;

          final p = {pivot.$3, pivot.$4};
          final w1 = {wing1.$3, wing1.$4};
          final w2 = {wing2.$3, wing2.$4};
          if (w1.intersection(p).length != 1) continue;
          if (w2.intersection(p).length != 1) continue;
          if (w1.intersection(p).first == w2.intersection(p).first) continue;
          final z = w1.intersection(w2);
          if (z.length != 1) continue;
          final digit = z.first;
          if (p.contains(digit)) continue;

          var changed = false;
          for (var r = 0; r < GridUtils.size; r++) {
            for (var c = 0; c < GridUtils.size; c++) {
              if ((r == wing1.$1 && c == wing1.$2) ||
                  (r == wing2.$1 && c == wing2.$2) ||
                  (r == pivot.$1 && c == pivot.$2)) {
                continue;
              }
              if (_sees(r, c, wing1.$1, wing1.$2) &&
                  _sees(r, c, wing2.$1, wing2.$2)) {
                if (candidates[r][c].remove(digit)) changed = true;
              }
            }
          }
          if (changed) {
            return _LogicStep(
              record: TechniqueStep(
                technique: SolvingTechnique.xyWing,
                description: 'XY-Wing eliminating $digit',
              ),
            );
          }
        }
      }
    }
    return null;
  }

  bool _sees(int r1, int c1, int r2, int c2) {
    if (r1 == r2 || c1 == c2) return true;
    return r1 ~/ 3 == r2 ~/ 3 && c1 ~/ 3 == c2 ~/ 3;
  }

  List<List<(int, int)>> _allUnits() {
    final units = <List<(int, int)>>[];
    for (var r = 0; r < GridUtils.size; r++) {
      units.add([for (var c = 0; c < GridUtils.size; c++) (r, c)]);
    }
    for (var c = 0; c < GridUtils.size; c++) {
      units.add([for (var r = 0; r < GridUtils.size; r++) (r, c)]);
    }
    for (var br = 0; br < 3; br++) {
      for (var bc = 0; bc < 3; bc++) {
        units.add([
          for (var r = br * 3; r < br * 3 + 3; r++)
            for (var c = bc * 3; c < bc * 3 + 3; c++) (r, c),
        ]);
      }
    }
    return units;
  }

  bool _setEquals(Set<int> a, Set<int> b) =>
      a.length == b.length && a.containsAll(b);

  bool _listEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _LogicStep {
  final TechniqueStep record;
  final (int, int, int)? placement;

  _LogicStep({required this.record, this.placement});
}
