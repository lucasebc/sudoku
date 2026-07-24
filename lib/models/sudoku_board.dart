import 'dart:math';

import 'package:flutter/foundation.dart';

import 'difficulty.dart';
import '../sudoku/sudoku_generator.dart';
import '../sudoku/statistics.dart';
import '../sudoku/hint_engine.dart';
import '../sudoku/solving_technique.dart';
import '../sudoku/grid_utils.dart';

/// Represents the state of a single Sudoku cell.
enum CellState { prefilled, user, empty }

/// Represents a single cell on the Sudoku board.
class SudokuCell {
  int value; // 0 means empty
  final bool prefilled;
  bool isError;
  final Set<int> notes;

  /// Notes present before the last filled value (used to restore on erase).
  Set<int>? previousNotes;

  SudokuCell({
    required this.value,
    required this.prefilled,
    this.isError = false,
    Set<int>? notes,
  }) : notes = notes ?? <int>{};

  CellState get state {
    if (prefilled) return CellState.prefilled;
    if (value != 0) return CellState.user;
    return CellState.empty;
  }
}

/// Contains game state and player actions for a Sudoku puzzle.
class SudokuBoard {
  static const int size = 9;
  static const int boxSize = 3;

  final List<List<SudokuCell>> cells;
  final List<List<int>> solution;
  final PuzzleStatistics? statistics;
  final List<_BoardSnapshot> _history = [];

  SudokuBoard._(this.cells, this.solution, {this.statistics});

  /// Creates a board aimed at [difficulty] using [SudokuGenerator].
  /// Prefer [generateAsync] on the UI thread to avoid freezes.
  factory SudokuBoard.generate({Difficulty difficulty = Difficulty.medium}) {
    final generated = SudokuGenerator().generate(difficulty);
    return SudokuBoard.fromGenerated(generated);
  }

  /// Generates off the UI isolate.
  static Future<SudokuBoard> generateAsync({
    Difficulty difficulty = Difficulty.medium,
  }) async {
    final generated = await compute(generatePuzzleForDifficulty, difficulty);
    return SudokuBoard.fromGenerated(generated);
  }

  /// Builds a board from a [GeneratedPuzzle].
  factory SudokuBoard.fromGenerated(GeneratedPuzzle generated) {
    final cells = List.generate(
      size,
      (r) => List.generate(
        size,
        (c) {
          final value = generated.puzzle[r][c];
          return SudokuCell(
            value: value,
            prefilled: value != 0,
          );
        },
      ),
    );
    return SudokuBoard._(
      cells,
      generated.solution,
      statistics: generated.statistics,
    );
  }

  /// Legacy helper: dig to an exact clue count (tests / tooling).
  factory SudokuBoard.generateWithClues(int clues) {
    final rng = Random();
    final solution = _generateSolution(rng);
    final puzzle = _createPuzzle(solution, clues, rng);
    return SudokuBoard._(puzzle, solution);
  }

  bool get canUndo => _history.isNotEmpty;

  /// Restores the board to the state before the last edit.
  bool undo() {
    if (_history.isEmpty) return false;
    final snapshot = _history.removeLast();
    snapshot.restoreInto(cells);
    _validateBoard();
    return true;
  }

  void _pushHistory() {
    _history.add(_BoardSnapshot.capture(cells));
    if (_history.length > 50) {
      _history.removeAt(0);
    }
  }

  void _clearHistory() => _history.clear();

  /// Returns true when the cell matches the solution and should stay locked.
  bool isCorrect(int row, int col) {
    final value = cells[row][col].value;
    return value != 0 && value == solution[row][col];
  }

  /// Returns true when the cell can still be edited by the player.
  bool isEditable(int row, int col) {
    return !cells[row][col].prefilled && !isCorrect(row, col);
  }

  /// Finds the next logical placement without applying it.
  HintPlacement? findHint() {
    final puzzle = [
      for (var r = 0; r < size; r++)
        [for (var c = 0; c < size; c++) cells[r][c].value],
    ];
    final hint = HintEngine().nextPlacement(puzzle);
    if (hint != null) return hint;

    // Fallback: first editable empty cell from the solution.
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (!isEditable(r, c)) continue;
        if (cells[r][c].value != 0) continue;
        return HintPlacement(
          row: r,
          col: c,
          value: solution[r][c],
          technique: SolvingTechnique.nakedSingle,
          unit: HintUnit.cell,
          description:
              'Looking at row ${r + 1}, column ${c + 1}: the only digit '
              'that fits here is ${solution[r][c]}.',
        );
      }
    }
    return null;
  }

  /// Applies a logical hint when possible; otherwise fills from the solution.
  /// Prefer [findHint] + [setCell] when the UI needs technique metadata.
  bool applyHint(int row, int col) {
    final hint = findHint();
    if (hint == null) return false;
    if (!isEditable(hint.row, hint.col)) return false;
    setCell(hint.row, hint.col, hint.value);
    return true;
  }

  /// Toggles a draft/note digit in an empty (or user) non-prefilled cell.
  void toggleNote(int row, int col, int number) {
    toggleNoteOnCells([(row, col)], number);
  }

  /// Batch toggle [number] on all editable [cells] with a single history entry.
  ///
  /// If every editable target already has [number], removes it from all;
  /// otherwise adds it to those that don't have it yet.
  void toggleNoteOnCells(Iterable<(int, int)> positions, int number) {
    final targets = [
      for (final (row, col) in positions)
        if (isEditable(row, col)) (row, col),
    ];
    if (targets.isEmpty) return;

    final allHave = targets.every(
      (pos) => cells[pos.$1][pos.$2].notes.contains(number),
    );

    _pushHistory();
    for (final (row, col) in targets) {
      final cell = cells[row][col];
      cell.value = 0;
      cell.isError = false;
      if (allHave) {
        cell.notes.remove(number);
      } else {
        cell.notes.add(number);
      }
    }
    _validateBoard();
  }

  /// Returns true when every cell is filled without errors.
  bool get isSolved {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (cells[row][col].value == 0 || cells[row][col].isError) {
          return false;
        }
      }
    }
    return true;
  }

  /// Sets a user value in a non-prefilled cell and updates error flags.
  void setCell(int row, int col, int value) {
    if (!isEditable(row, col)) return;
    _pushHistory();
    final cell = cells[row][col];

    // Keep drafts so erase can restore them after a wrong fill.
    if (cell.notes.isNotEmpty) {
      cell.previousNotes = {...cell.notes};
    }

    cell.value = value;
    cell.notes.clear();

    if (value == solution[row][col]) {
      _removeNoteFromUnits(row, col, value);
      cell.previousNotes = null;
    }

    _validateBoard();
  }

  /// Clears a user-entered cell, restoring drafts if the fill was wrong.
  void clearCell(int row, int col) {
    if (!isEditable(row, col)) return;
    _pushHistory();
    final cell = cells[row][col];
    final restoreNotes = cell.value != 0 &&
        cell.value != solution[row][col] &&
        cell.previousNotes != null;

    cell.value = 0;
    cell.isError = false;
    cell.notes.clear();
    if (restoreNotes) {
      cell.notes.addAll(cell.previousNotes!);
    }
    cell.previousNotes = null;
    _validateBoard();
  }

  /// Clears all user-entered values and notes, keeping the original clues.
  void reset() {
    _clearHistory();
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final cell = cells[row][col];
        if (cell.prefilled) continue;
        cell.value = 0;
        cell.isError = false;
        cell.notes.clear();
        cell.previousNotes = null;
      }
    }
  }

  /// Removes [number] from draft notes in the same row, column and box.
  void _removeNoteFromUnits(int row, int col, int number) {
    for (int c = 0; c < size; c++) {
      cells[row][c].notes.remove(number);
    }
    for (int r = 0; r < size; r++) {
      cells[r][col].notes.remove(number);
    }
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (int r = boxRow; r < boxRow + boxSize; r++) {
      for (int c = boxCol; c < boxCol + boxSize; c++) {
        cells[r][c].notes.remove(number);
      }
    }
  }

  /// Marks errors for wrong answers and for every conflicting filled instance
  /// in the same row, column or box.
  void _validateBoard() {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        cells[row][col].isError = false;
      }
    }

    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final cell = cells[row][col];
        final value = cell.value;
        if (value == 0) continue;

        final wrong =
            !cell.prefilled && value != solution[row][col];
        final conflict = _hasConflict(row, col, value);
        if (wrong || conflict) {
          cell.isError = true;
        }
      }
    }
  }

  /// Returns true if [value] at ([row], [col]) also appears elsewhere in the
  /// same row, column or 3×3 box.
  bool _hasConflict(int row, int col, int value) {
    for (int c = 0; c < size; c++) {
      if (c != col && cells[row][c].value == value) return true;
    }
    for (int r = 0; r < size; r++) {
      if (r != row && cells[r][col].value == value) return true;
    }
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (int r = boxRow; r < boxRow + boxSize; r++) {
      for (int c = boxCol; c < boxCol + boxSize; c++) {
        if ((r != row || c != col) && cells[r][c].value == value) {
          return true;
        }
      }
    }
    return false;
  }

  /// True when [number] is the only note of that digit in the cell's row,
  /// column **and** box (avoids bolding duplicates within a house).
  bool isUniqueNote(int row, int col, int number) {
    if (!cells[row][col].notes.contains(number)) return false;
    return _noteCountInRow(row, number) == 1 &&
        _noteCountInCol(col, number) == 1 &&
        _noteCountInBox(row, col, number) == 1;
  }

  int _noteCountInRow(int row, int number) {
    var count = 0;
    for (int c = 0; c < size; c++) {
      if (cells[row][c].notes.contains(number)) count++;
    }
    return count;
  }

  int _noteCountInCol(int col, int number) {
    var count = 0;
    for (int r = 0; r < size; r++) {
      if (cells[r][col].notes.contains(number)) count++;
    }
    return count;
  }

  int _noteCountInBox(int row, int col, int number) {
    var count = 0;
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (int r = boxRow; r < boxRow + boxSize; r++) {
      for (int c = boxCol; c < boxCol + boxSize; c++) {
        if (cells[r][c].notes.contains(number)) count++;
      }
    }
    return count;
  }

  // ---------------------------------------------------------------------------
  // Legacy generation helpers (exact clue count)
  // ---------------------------------------------------------------------------

  static List<List<int>> _generateSolution(Random rng) {
    final grid = GridUtils.empty();
    bool fill() {
      for (int row = 0; row < size; row++) {
        for (int col = 0; col < size; col++) {
          if (grid[row][col] != 0) continue;
          final numbers = List.generate(size, (i) => i + 1)..shuffle(rng);
          for (final num in numbers) {
            if (!GridUtils.isValidPlacement(grid, row, col, num)) continue;
            grid[row][col] = num;
            if (fill()) return true;
            grid[row][col] = 0;
          }
          return false;
        }
      }
      return true;
    }

    fill();
    return grid;
  }

  static List<List<SudokuCell>> _createPuzzle(
    List<List<int>> solution,
    int clues,
    Random rng,
  ) {
    final positions = [
      for (int r = 0; r < size; r++)
        for (int c = 0; c < size; c++) [r, c]
    ]..shuffle(rng);

    final puzzle = List.generate(
      size,
      (r) => List.generate(
        size,
        (c) => SudokuCell(value: solution[r][c], prefilled: true),
      ),
    );

    int removed = 0;
    final target = size * size - clues;
    for (final pos in positions) {
      if (removed >= target) break;
      puzzle[pos[0]][pos[1]] = SudokuCell(value: 0, prefilled: false);
      removed++;
    }

    return puzzle;
  }
}

class _CellSnapshot {
  final int value;
  final Set<int> notes;
  final Set<int>? previousNotes;

  _CellSnapshot({
    required this.value,
    required this.notes,
    required this.previousNotes,
  });
}

class _BoardSnapshot {
  final List<List<_CellSnapshot>> cells;

  _BoardSnapshot(this.cells);

  factory _BoardSnapshot.capture(List<List<SudokuCell>> cells) {
    return _BoardSnapshot([
      for (final row in cells)
        [
          for (final cell in row)
            _CellSnapshot(
              value: cell.value,
              notes: {...cell.notes},
              previousNotes:
                  cell.previousNotes == null ? null : {...cell.previousNotes!},
            ),
        ],
    ]);
  }

  void restoreInto(List<List<SudokuCell>> cells) {
    for (var row = 0; row < SudokuBoard.size; row++) {
      for (var col = 0; col < SudokuBoard.size; col++) {
        final snap = this.cells[row][col];
        final cell = cells[row][col];
        if (cell.prefilled) continue;
        cell.value = snap.value;
        cell.notes
          ..clear()
          ..addAll(snap.notes);
        cell.previousNotes =
            snap.previousNotes == null ? null : {...snap.previousNotes!};
        cell.isError = false;
      }
    }
  }
}
