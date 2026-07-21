import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
    final colors = Theme.of(context).colorScheme;
    final outerBorder = colors.primary;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Prefer full device width; only shrink if height is too tight.
        final side = constraints.maxHeight.isFinite &&
                constraints.maxHeight < constraints.maxWidth
            ? constraints.maxHeight
            : constraints.maxWidth;
        final fontSize = (side / SudokuBoard.size) * 0.72;

        return Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: side,
            height: side,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: outerBorder, width: 2.5),
              ),
              child: Column(
                children: List.generate(SudokuBoard.size, (row) {
                  return Expanded(
                    child: Row(
                      children: List.generate(SudokuBoard.size, (col) {
                        return Expanded(
                          child: _SudokuCell(
                            cell: board.cells[row][col],
                            isSelected:
                                selectedRow == row && selectedCol == col,
                            isHighlighted: _isHighlighted(row, col),
                            showThickRight: (col + 1) % 3 == 0 && col != 8,
                            showThickBottom: (row + 1) % 3 == 0 && row != 8,
                            fontSize: fontSize,
                            isUniqueNote: (number) =>
                                board.isUniqueNote(row, col, number),
                            onTap: () => onCellTap((row, col)),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),
            ),
          ),
        );
      },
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
  final double fontSize;
  final bool Function(int number) isUniqueNote;
  final VoidCallback onTap;

  const _SudokuCell({
    required this.cell,
    required this.isSelected,
    required this.isHighlighted,
    required this.showThickRight,
    required this.showThickBottom,
    required this.fontSize,
    required this.isUniqueNote,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final thinBorder = colors.primary.withOpacity(0.35);
    final thickBorder = colors.primary.withOpacity(0.85);

    Color bgColor;
    if (isSelected) {
      bgColor = colors.primary.withOpacity(0.35);
    } else if (isHighlighted) {
      bgColor = colors.primary.withOpacity(0.12);
    } else {
      bgColor = colors.surfaceContainerLowest;
    }

    Color textColor;
    if (cell.isError) {
      textColor = colors.error;
    } else if (cell.prefilled) {
      textColor = colors.onSurfaceVariant;
    } else {
      textColor = colors.primary;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border(
            right: BorderSide(
              color: showThickRight ? thickBorder : thinBorder,
              width: showThickRight ? 2.5 : 0.5,
            ),
            bottom: BorderSide(
              color: showThickBottom ? thickBorder : thinBorder,
              width: showThickBottom ? 2.5 : 0.5,
            ),
          ),
        ),
        child: Center(
          child: cell.value != 0
              ? Text(
                  '${cell.value}',
                  style: GoogleFonts.outfit(
                    fontSize: cell.prefilled ? fontSize * 0.82 : fontSize,
                    fontWeight: FontWeight.w300,
                    color: textColor,
                    height: 1,
                  ),
                )
              : cell.notes.isNotEmpty
                  ? _NotesGrid(
                      notes: cell.notes,
                      color: colors.onSurfaceVariant,
                      fontSize: fontSize * 0.42,
                      isUniqueNote: isUniqueNote,
                    )
                  : null,
        ),
      ),
    );
  }
}

class _NotesGrid extends StatelessWidget {
  final Set<int> notes;
  final Color color;
  final double fontSize;
  final bool Function(int number) isUniqueNote;

  const _NotesGrid({
    required this.notes,
    required this.color,
    required this.fontSize,
    required this.isUniqueNote,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Column(
        children: [
          for (var row = 0; row < 3; row++)
            Expanded(
              child: Row(
                children: [
                  for (var col = 0; col < 3; col++)
                    Expanded(
                      child: Center(
                        child: notes.contains(row * 3 + col + 1)
                            ? Text(
                                '${row * 3 + col + 1}',
                                style: GoogleFonts.outfit(
                                  fontSize: fontSize,
                                  fontWeight: isUniqueNote(row * 3 + col + 1)
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: color,
                                  height: 1,
                                ),
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
