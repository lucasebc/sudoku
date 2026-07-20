import 'package:flutter/material.dart';
import '../models/sudoku_board.dart';

/// Displays the 9×9 Sudoku grid.
class SudokuGrid extends StatelessWidget {
  final SudokuBoard board;
  final int? selectedRow;
  final int? selectedCol;
  final ValueChanged<(int, int)> onCellTap;

  const SudokuGrid({
    super.key,
    required this.board,
    required this.selectedRow,
    required this.selectedCol,
    required this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 2.5),
        ),
        child: Column(
          children: List.generate(SudokuBoard.size, (row) {
            return Expanded(
              child: Row(
                children: List.generate(SudokuBoard.size, (col) {
                  return Expanded(
                    child: _SudokuCell(
                      cell: board.cells[row][col],
                      isSelected: selectedRow == row && selectedCol == col,
                      isHighlighted: _isHighlighted(row, col),
                      showThickRight: (col + 1) % 3 == 0 && col != 8,
                      showThickBottom: (row + 1) % 3 == 0 && row != 8,
                      onTap: () => onCellTap((row, col)),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ),
    );
  }

  bool _isHighlighted(int row, int col) {
    if (selectedRow == null || selectedCol == null) return false;
    if (row == selectedRow || col == selectedCol) return true;
    final boxRow = (selectedRow! ~/ 3) * 3;
    final boxCol = (selectedCol! ~/ 3) * 3;
    return row >= boxRow &&
        row < boxRow + 3 &&
        col >= boxCol &&
        col < boxCol + 3;
  }
}

class _SudokuCell extends StatelessWidget {
  final SudokuCell cell;
  final bool isSelected;
  final bool isHighlighted;
  final bool showThickRight;
  final bool showThickBottom;
  final VoidCallback onTap;

  const _SudokuCell({
    required this.cell,
    required this.isSelected,
    required this.isHighlighted,
    required this.showThickRight,
    required this.showThickBottom,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color bgColor;
    if (isSelected) {
      bgColor = theme.colorScheme.primary.withOpacity(0.35);
    } else if (isHighlighted) {
      bgColor = theme.colorScheme.primary.withOpacity(0.10);
    } else {
      bgColor = Colors.white;
    }

    Color textColor;
    if (cell.isError) {
      textColor = Colors.red;
    } else if (cell.prefilled) {
      textColor = Colors.black87;
    } else {
      textColor = theme.colorScheme.primary;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            right: BorderSide(
              color: Colors.black,
              width: showThickRight ? 2.5 : 0.5,
            ),
            bottom: BorderSide(
              color: Colors.black,
              width: showThickBottom ? 2.5 : 0.5,
            ),
          ),
        ),
        child: Center(
          child: cell.value != 0
              ? Text(
                  '${cell.value}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: cell.prefilled ? FontWeight.bold : FontWeight.normal,
                    color: textColor,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
