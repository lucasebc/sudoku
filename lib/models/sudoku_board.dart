import 'dart:math';

/// Represents the state of a single Sudoku cell.
enum CellState { prefilled, user, empty }

/// Represents a single cell on the Sudoku board.
class SudokuCell {
  int value; // 0 means empty
  final bool prefilled;
  bool isError;

  SudokuCell({
    required this.value,
    required this.prefilled,
    this.isError = false,
  });

  CellState get state {
    if (prefilled) return CellState.prefilled;
    if (value != 0) return CellState.user;
    return CellState.empty;
  }
}

/// Contains all game logic for generating, solving and validating a Sudoku puzzle.
class SudokuBoard {
  static const int size = 9;
  static const int boxSize = 3;

  final List<List<SudokuCell>> cells;

  SudokuBoard._(this.cells);

  /// Creates a new Sudoku board with a generated puzzle.
  factory SudokuBoard.generate({int clues = 36}) {
    final solution = _generateSolution();
    final puzzle = _createPuzzle(solution, clues);
    return SudokuBoard._(puzzle);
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
    if (cells[row][col].prefilled) return;
    cells[row][col].value = value;
    _validateBoard();
  }

  /// Clears a user-entered cell.
  void clearCell(int row, int col) {
    if (cells[row][col].prefilled) return;
    cells[row][col].value = 0;
    cells[row][col].isError = false;
    _validateBoard();
  }

  /// Marks cells that conflict with another cell in the same row, column or box.
  void _validateBoard() {
    // Reset all error flags.
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        cells[row][col].isError = false;
      }
    }

    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final value = cells[row][col].value;
        if (value == 0) continue;
        if (_hasConflict(row, col, value)) {
          cells[row][col].isError = true;
        }
      }
    }
  }

  /// Returns true if [value] at ([row], [col]) conflicts with any other cell.
  bool _hasConflict(int row, int col, int value) {
    // Check row.
    for (int c = 0; c < size; c++) {
      if (c != col && cells[row][c].value == value) return true;
    }
    // Check column.
    for (int r = 0; r < size; r++) {
      if (r != row && cells[r][col].value == value) return true;
    }
    // Check 3×3 box.
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (int r = boxRow; r < boxRow + boxSize; r++) {
      for (int c = boxCol; c < boxCol + boxSize; c++) {
        if ((r != row || c != col) && cells[r][c].value == value) return true;
      }
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // Puzzle generation helpers
  // ---------------------------------------------------------------------------

  /// Generates a fully solved, valid Sudoku grid.
  static List<List<int>> _generateSolution() {
    final grid = List.generate(size, (_) => List.filled(size, 0));
    _fillGrid(grid, Random());
    return grid;
  }

  static bool _fillGrid(List<List<int>> grid, Random rng) {
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        if (grid[row][col] != 0) continue;
        final numbers = List.generate(size, (i) => i + 1)..shuffle(rng);
        for (final num in numbers) {
          if (_isValidPlacement(grid, row, col, num)) {
            grid[row][col] = num;
            if (_fillGrid(grid, rng)) return true;
            grid[row][col] = 0;
          }
        }
        return false;
      }
    }
    return true;
  }

  static bool _isValidPlacement(
      List<List<int>> grid, int row, int col, int num) {
    // Row check.
    for (int c = 0; c < size; c++) {
      if (grid[row][c] == num) return false;
    }
    // Column check.
    for (int r = 0; r < size; r++) {
      if (grid[r][col] == num) return false;
    }
    // Box check.
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (int r = boxRow; r < boxRow + boxSize; r++) {
      for (int c = boxCol; c < boxCol + boxSize; c++) {
        if (grid[r][c] == num) return false;
      }
    }
    return true;
  }

  /// Creates a puzzle by removing cells from [solution] until [clues] remain.
  static List<List<SudokuCell>> _createPuzzle(
      List<List<int>> solution, int clues) {
    final rng = Random();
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
