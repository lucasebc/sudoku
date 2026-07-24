import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/sudoku_board.dart';

/// Displays the 9×9 Sudoku grid.
class SudokuGrid extends StatefulWidget {
  final SudokuBoard board;
  final Set<(int, int)> selectedCells;
  final (int, int)? highlightAnchor;
  final (int, int)? hintAnchor;
  final int? highlightedDigit;
  final bool draftMode;
  final (int, int)? feedbackCell;
  final bool feedbackCorrect;
  final int feedbackToken;
  final ValueChanged<(int, int)> onCellTap;
  final VoidCallback onSelectionDragStart;
  final ValueChanged<(int, int)> onCellDragged;

  const SudokuGrid({
    super.key,
    required this.board,
    required this.selectedCells,
    required this.highlightAnchor,
    this.hintAnchor,
    this.highlightedDigit,
    required this.draftMode,
    this.feedbackCell,
    this.feedbackCorrect = false,
    this.feedbackToken = 0,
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

  bool _isHintHighlighted(int row, int col) {
    final anchor = widget.hintAnchor;
    if (anchor == null) return false;
    final (hintRow, hintCol) = anchor;
    // Always emphasize the related houses of the hinted cell.
    if (row == hintRow || col == hintCol) return true;
    final boxRow = (hintRow ~/ 3) * 3;
    final boxCol = (hintCol ~/ 3) * 3;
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
                              isHintHighlighted: _isHintHighlighted(row, col),
                              matchesDigit: widget.highlightedDigit != null &&
                                  widget.board.cells[row][col].value ==
                                      widget.highlightedDigit,
                              highlightedDigit: widget.highlightedDigit,
                              showThickRight: (col + 1) % 3 == 0 && col != 8,
                              showThickBottom: (row + 1) % 3 == 0 && row != 8,
                              fontSize: fontSize,
                              isUniqueNote: (number) =>
                                  widget.board.isUniqueNote(row, col, number),
                              playFeedback: widget.feedbackCell == (row, col),
                              feedbackCorrect: widget.feedbackCorrect,
                              feedbackToken: widget.feedbackToken,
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

class _SudokuCell extends StatefulWidget {
  final SudokuCell cell;
  final bool isSelected;
  final _SelectionBorder selectionBorder;
  final _SelectionCorners selectionCorners;
  final bool isHighlighted;
  final bool isHintHighlighted;
  final bool matchesDigit;
  final int? highlightedDigit;
  final bool showThickRight;
  final bool showThickBottom;
  final double fontSize;
  final bool Function(int number) isUniqueNote;
  final bool playFeedback;
  final bool feedbackCorrect;
  final int feedbackToken;

  const _SudokuCell({
    required this.cell,
    required this.isSelected,
    required this.selectionBorder,
    required this.selectionCorners,
    required this.isHighlighted,
    required this.isHintHighlighted,
    required this.matchesDigit,
    required this.highlightedDigit,
    required this.showThickRight,
    required this.showThickBottom,
    required this.fontSize,
    required this.isUniqueNote,
    required this.playFeedback,
    required this.feedbackCorrect,
    required this.feedbackToken,
  });

  @override
  State<_SudokuCell> createState() => _SudokuCellState();
}

class _SudokuCellState extends State<_SudokuCell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _shake;
  bool _correctFeedback = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.12), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1), weight: 60),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -3.5), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -3.5, end: 3.5), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 3.5, end: -2.5), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -2.5, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(covariant _SudokuCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playFeedback &&
        widget.feedbackToken != oldWidget.feedbackToken) {
      _correctFeedback = widget.feedbackCorrect;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final thinBorder = colors.primary.withOpacity(0.35);
    final thickBorder = colors.primary.withOpacity(0.85);

    Color bgColor;
    if (widget.isSelected) {
      bgColor = colors.primary.withOpacity(0.35);
    } else if (widget.isHintHighlighted) {
      bgColor = const Color(0xFFFFB300).withOpacity(0.28);
    } else if (widget.matchesDigit) {
      bgColor = colors.primary.withOpacity(0.18);
    } else if (widget.isHighlighted) {
      bgColor = colors.primary.withOpacity(0.12);
    } else {
      bgColor = colors.surfaceContainerLowest;
    }

    Color textColor;
    if (widget.cell.isError) {
      textColor = colors.error;
    } else if (widget.cell.prefilled) {
      textColor = colors.onSurfaceVariant;
    } else {
      textColor = colors.primary;
    }

    const inset = 1.5;
    const borderWidth = 2.0;
    final edge = BorderSide(color: colors.primary, width: borderWidth);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final flash = _controller.isAnimating
            ? (_correctFeedback
                    ? const Color(0xFF2E7D32)
                    : colors.error)
                .withOpacity(0.22 * (1 - _controller.value))
            : null;
        final dx = (!_correctFeedback && _controller.isAnimating)
            ? _shake.value
            : 0.0;
        final scale = (_correctFeedback && _controller.isAnimating)
            ? _scale.value
            : 1.0;

        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                color: flash != null
                    ? Color.alphaBlend(flash, bgColor)
                    : bgColor,
                border: Border(
                  right: BorderSide(
                    color: widget.showThickRight ? thickBorder : thinBorder,
                    width: widget.showThickRight ? 2.5 : 0.5,
                  ),
                  bottom: BorderSide(
                    color: widget.showThickBottom ? thickBorder : thinBorder,
                    width: widget.showThickBottom ? 2.5 : 0.5,
                  ),
                ),
              ),
              child: child,
            ),
          ),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            margin: EdgeInsets.only(
              top: widget.selectionBorder.top ? inset : 0,
              right: widget.selectionBorder.right ? inset : 0,
              bottom: widget.selectionBorder.bottom ? inset : 0,
              left: widget.selectionBorder.left ? inset : 0,
            ),
            decoration: widget.selectionBorder.any
                ? BoxDecoration(
                    border: Border(
                      top: widget.selectionBorder.top
                          ? edge
                          : BorderSide.none,
                      right: widget.selectionBorder.right
                          ? edge
                          : BorderSide.none,
                      bottom: widget.selectionBorder.bottom
                          ? edge
                          : BorderSide.none,
                      left: widget.selectionBorder.left
                          ? edge
                          : BorderSide.none,
                    ),
                  )
                : null,
            child: Center(
              child: widget.cell.value != 0
                  ? Text(
                      '${widget.cell.value}',
                      style: GoogleFonts.outfit(
                        fontSize: widget.cell.prefilled
                            ? widget.fontSize * 0.82
                            : widget.fontSize,
                        fontWeight: FontWeight.w300,
                        color: textColor,
                        height: 1,
                      ),
                    )
                  : widget.cell.notes.isNotEmpty
                      ? _NotesGrid(
                          notes: widget.cell.notes,
                          color: colors.onSurfaceVariant,
                          highlightColor: colors.primary,
                          fontSize: widget.fontSize * 0.42,
                          highlightedDigit: widget.highlightedDigit,
                          isUniqueNote: widget.isUniqueNote,
                        )
                      : null,
            ),
          ),
          if (widget.selectionCorners.any)
            CustomPaint(
              painter: _InvertedCornerPainter(
                color: colors.primary,
                inset: inset,
                borderWidth: borderWidth,
                corners: widget.selectionCorners,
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
  final Color highlightColor;
  final double fontSize;
  final int? highlightedDigit;
  final bool Function(int number) isUniqueNote;

  const _NotesGrid({
    required this.notes,
    required this.color,
    required this.highlightColor,
    required this.fontSize,
    required this.highlightedDigit,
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
                            ? Builder(
                                builder: (context) {
                                  final number = row * 3 + col + 1;
                                  final isMatch =
                                      highlightedDigit == number;
                                  return Text(
                                    '$number',
                                    style: GoogleFonts.outfit(
                                      fontSize: fontSize *
                                          (isMatch ? 1.08 : 1),
                                      fontWeight: isUniqueNote(number)
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isMatch
                                          ? highlightColor
                                          : color,
                                      height: 1,
                                    ),
                                  );
                                },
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
