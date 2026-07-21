/// Shared helpers for 9×9 Sudoku grids (`0` = empty).
abstract final class GridUtils {
  static const int size = 9;
  static const int boxSize = 3;

  static List<List<int>> copy(List<List<int>> grid) => [
        for (final row in grid) [...row],
      ];

  static List<List<int>> empty() =>
      List.generate(size, (_) => List.filled(size, 0));

  static int clueCount(List<List<int>> grid) {
    var count = 0;
    for (final row in grid) {
      for (final value in row) {
        if (value != 0) count++;
      }
    }
    return count;
  }

  static bool isComplete(List<List<int>> grid) {
    for (final row in grid) {
      for (final value in row) {
        if (value == 0) return false;
      }
    }
    return true;
  }

  static bool isValidPlacement(List<List<int>> grid, int row, int col, int num) {
    for (var c = 0; c < size; c++) {
      if (grid[row][c] == num) return false;
    }
    for (var r = 0; r < size; r++) {
      if (grid[r][col] == num) return false;
    }
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (var r = boxRow; r < boxRow + boxSize; r++) {
      for (var c = boxCol; c < boxCol + boxSize; c++) {
        if (grid[r][c] == num) return false;
      }
    }
    return true;
  }

  static Set<int> candidatesFor(List<List<int>> grid, int row, int col) {
    if (grid[row][col] != 0) return {};
    final used = <int>{};
    for (var c = 0; c < size; c++) {
      if (grid[row][c] != 0) used.add(grid[row][c]);
    }
    for (var r = 0; r < size; r++) {
      if (grid[r][col] != 0) used.add(grid[r][col]);
    }
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (var r = boxRow; r < boxRow + boxSize; r++) {
      for (var c = boxCol; c < boxCol + boxSize; c++) {
        if (grid[r][c] != 0) used.add(grid[r][c]);
      }
    }
    return {
      for (var n = 1; n <= size; n++)
        if (!used.contains(n)) n,
    };
  }

  static List<List<Set<int>>> buildCandidates(List<List<int>> grid) {
    return List.generate(
      size,
      (r) => List.generate(size, (c) => candidatesFor(grid, r, c)),
    );
  }

  static void place(
    List<List<int>> grid,
    List<List<Set<int>>> candidates,
    int row,
    int col,
    int value,
  ) {
    grid[row][col] = value;
    candidates[row][col].clear();
    for (var c = 0; c < size; c++) {
      candidates[row][c].remove(value);
    }
    for (var r = 0; r < size; r++) {
      candidates[r][col].remove(value);
    }
    final boxRow = (row ~/ boxSize) * boxSize;
    final boxCol = (col ~/ boxSize) * boxSize;
    for (var r = boxRow; r < boxRow + boxSize; r++) {
      for (var c = boxCol; c < boxCol + boxSize; c++) {
        candidates[r][c].remove(value);
      }
    }
  }
}
