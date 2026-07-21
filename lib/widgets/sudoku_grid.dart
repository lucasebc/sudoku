import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/sudoku_board.dart';

/// Displays the 9×9 Sudoku grid.
class SudokuGrid extends StatefulWidget {
  final SudokuBoard board;
  final Set<(int, int)> selectedCells;
  final (int, int)? highlightAnchor;
  final bool draftMode;
  final ValueChanged<(int, int)> onCellTap;
  final VoidCallback onSelectionDragStart;
  final ValueChanged<(int, int)> onCellDragged;

  const SudokuGrid({
    super.key,
    required this.board,
    required this.selectedCells,
    required this.highlightAnchor,
    required this.draftMode,
    required this.onCellTap,
    required this.onSelectionDragStart,
    required this.onCellDragged,
  });

  @override
  State<SudokuGrid> createState() => _SudokuGridState();
}

class _SudokuGridState extends State<SudokuGrid> {
  final GlobalKey _gridKey = GlobalKey();
  bool _isDragging = false;
  bool _suppressNextTap = false;
  (int, int)? _lastDragCell;

  (int, int)? _cellAt(Offset localPosition, double side) {
    final cellSize = side / SudokuBoard.size;
    final col = (localPosition.dx / cellSize).floor();
    final row = (localPosition.dy / cellSize).floor();
    if (row < 0 || row >= SudokuBoard.size || col < 0 || col >= SudokuBoard.size) {
      return null;
    }
    return (row, col);
  }

  void _handleDrag(Offset globalPosition, double side) {
    if (!widget.draftMode) return;
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(globalPosition);
    final cell = _cellAt(local, side);
    if (cell == null || cell == _lastDragCell) return;
    _lastDragCell = cell;
    _suppressNextTap = true;
    widget.onCellDragged(cell);
  }

  bool _isHighlighted(int row, int col) {
    final anchor = widget.highlightAnchor;
    if (anchor == null) return false;
    final (selectedRow, selectedCol) = anchor;
    if (row == selectedRow || col == selectedCol) return true;
    final boxRow = (selectedRow ~/ 3) * 3;
    final boxCol = (selectedCol ~/ 3) * 3;
    return row >= boxRow &&
        row < boxRow + 3 &&
        col >= boxCol &&
        col < boxCol + 3;
  }

  /// Outer edges of the selection only (shared edges between selected neighbors
  /// are omitted so the outline reads as one connected shape).
  _SelectionBorder _selectionBorder(int row, int col) {
    const none = _SelectionBorder();
    if (!widget.selectedCells.contains((row, col))) return none;

    bool selected(int r, int c) => widget.selectedCells.contains((r, c));

    return _SelectionBorder(
      top: !selected(row - 1, col),
      right: !selected(row, col + 1),
      bottom: !selected(row + 1, col),
      left: !selected(row, col - 1),
    );
  }

  /// Concave (inverted) corners where an L-bend leaves a gap in the outline.
  _SelectionCorners _selectionCorners(int row, int col) {
    const none = _SelectionCorners();
    if (!widget.selectedCells.contains((row, col))) return none;

    bool selected(int r, int c) => widget.selectedCells.contains((r, c));

    return _SelectionCorners(
      topLeft: selected(row - 1, col) &&
          selected(row, col - 1) &&
          !selected(row - 1, col - 1),
      topRight: selected(row - 1, col) &&
          selected(row, col + 1) &&
          !selected(row - 1, col + 1),
      bottomLeft: selected(row + 1, col) &&
          selected(row, col - 1) &&
          !selected(row + 1, col - 1),
      bottomRight: selected(row + 1, col) &&
          selected(row, col + 1) &&
          !selected(row + 1, col + 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final outerBorder = colors.primary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxHeight.isFinite &&
                constraints.maxHeight < constraints.maxWidth
            ? constraints.maxHeight
            : constraints.maxWidth;
        final fontSize = (side / SudokuBoard.size) * 0.72;

        return Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            key: _gridKey,
            width: side,
            height: side,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                if (_isDragging || _suppressNextTap) {
                  _suppressNextTap = false;
                  return;
                }
                final cell = _cellAt(details.localPosition, side);
                if (cell != null) widget.onCellTap(cell);
              },
              onPanStart: widget.draftMode
                  ? (details) {
                      _isDragging = true;
                      _suppressNextTap = false;
                      _lastDragCell = null;
                      widget.onSelectionDragStart();
                      _handleDrag(details.globalPosition, side);
                    }
                  : null,
              onPanUpdate: widget.draftMode
                  ? (details) => _handleDrag(details.globalPosition, side)
                  : null,
              onPanEnd: widget.draftMode
                  ? (_) {
                      _isDragging = false;
                      _lastDragCell = null;
                    }
                  : null,
              onPanCancel: widget.draftMode
                  ? () {
                      _isDragging = false;
                      _lastDragCell = null;
                      _suppressNextTap = false;
                    }
                  : null,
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
                              cell: widget.board.cells[row][col],
                              isSelected:
                                  widget.selectedCells.contains((row, col)),
                              selectionBorder: _selectionBorder(row, col),
                              selectionCorners: _selectionCorners(row, col),
                              isHighlighted: _isHighlighted(row, col),
                              showThickRight: (col + 1) % 3 == 0 && col != 8,
                              showThickBottom: (row + 1) % 3 == 0 && row != 8,
                              fontSize: fontSize,
                              isUniqueNote: (number) =>
                                  widget.board.isUniqueNote(row, col, number),
                            ),
                          );
                        }),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SelectionBorder {
  final bool top;
  final bool right;
  final bool bottom;
  final bool left;

  const _SelectionBorder({
    this.top = false,
    this.right = false,
    this.bottom = false,
    this.left = false,
  });

  bool get any => top || right || bottom || left;
}

class _SelectionCorners {
  final bool topLeft;
  final bool topRight;
  final bool bottomLeft;
  final bool bottomRight;

  const _SelectionCorners({
    this.topLeft = false,
    this.topRight = false,
    this.bottomLeft = false,
    this.bottomRight = false,
  });

  bool get any => topLeft || topRight || bottomLeft || bottomRight;
}

class _SudokuCell extends StatelessWidget {
  final SudokuCell cell;
  final bool isSelected;
  final _SelectionBorder selectionBorder;
  final _SelectionCorners selectionCorners;
  final bool isHighlighted;
  final bool showThickRight;
  final bool showThickBottom;
  final double fontSize;
  final bool Function(int number) isUniqueNote;

  const _SudokuCell({
    required this.cell,
    required this.isSelected,
    required this.selectionBorder,
    required this.selectionCorners,
    required this.isHighlighted,
    required this.showThickRight,
    required this.showThickBottom,
    required this.fontSize,
    required this.isUniqueNote,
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

    const inset = 1.5;
    const borderWidth = 2.0;
    final edge = BorderSide(color: colors.primary, width: borderWidth);

    return Container(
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
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            margin: EdgeInsets.only(
              top: selectionBorder.top ? inset : 0,
              right: selectionBorder.right ? inset : 0,
              bottom: selectionBorder.bottom ? inset : 0,
              left: selectionBorder.left ? inset : 0,
            ),
            decoration: selectionBorder.any
                ? BoxDecoration(
                    border: Border(
                      top: selectionBorder.top ? edge : BorderSide.none,
                      right: selectionBorder.right ? edge : BorderSide.none,
                      bottom: selectionBorder.bottom ? edge : BorderSide.none,
                      left: selectionBorder.left ? edge : BorderSide.none,
                    ),
                  )
                : null,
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
          if (selectionCorners.any)
            CustomPaint(
              painter: _InvertedCornerPainter(
                color: colors.primary,
                inset: inset,
                borderWidth: borderWidth,
                corners: selectionCorners,
              ),
            ),
        ],
      ),
    );
  }
}

/// Paints concave L-corners so the selection outline stays continuous.
class _InvertedCornerPainter extends CustomPainter {
  final Color color;
  final double inset;
  final double borderWidth;
  final _SelectionCorners corners;

  const _InvertedCornerPainter({
    required this.color,
    required this.inset,
    required this.borderWidth,
    required this.corners,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final iw = inset;
    final bw = borderWidth;
    final w = size.width;
    final h = size.height;

    if (corners.bottomRight) {
      canvas.drawPath(
        Path()
          ..moveTo(w, h - iw - bw)
          ..lineTo(w, h - iw)
          ..lineTo(w - iw, h - iw)
          ..lineTo(w - iw, h)
          ..lineTo(w - iw - bw, h)
          ..lineTo(w - iw - bw, h - iw - bw)
          ..close(),
        paint,
      );
    }
    if (corners.bottomLeft) {
      canvas.drawPath(
        Path()
          ..moveTo(0, h - iw - bw)
          ..lineTo(0, h - iw)
          ..lineTo(iw, h - iw)
          ..lineTo(iw, h)
          ..lineTo(iw + bw, h)
          ..lineTo(iw + bw, h - iw - bw)
          ..close(),
        paint,
      );
    }
    if (corners.topRight) {
      canvas.drawPath(
        Path()
          ..moveTo(w, iw + bw)
          ..lineTo(w, iw)
          ..lineTo(w - iw, iw)
          ..lineTo(w - iw, 0)
          ..lineTo(w - iw - bw, 0)
          ..lineTo(w - iw - bw, iw + bw)
          ..close(),
        paint,
      );
    }
    if (corners.topLeft) {
      canvas.drawPath(
        Path()
          ..moveTo(0, iw + bw)
          ..lineTo(0, iw)
          ..lineTo(iw, iw)
          ..lineTo(iw, 0)
          ..lineTo(iw + bw, 0)
          ..lineTo(iw + bw, iw + bw)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _InvertedCornerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.inset != inset ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.corners.topLeft != corners.topLeft ||
        oldDelegate.corners.topRight != corners.topRight ||
        oldDelegate.corners.bottomLeft != corners.bottomLeft ||
        oldDelegate.corners.bottomRight != corners.bottomRight;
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
