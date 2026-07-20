import 'package:flutter/material.dart';
import '../models/sudoku_board.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';

/// The main game screen that wires together the board, grid and number pad.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late SudokuBoard _board;
  int? _selectedRow;
  int? _selectedCol;

  @override
  void initState() {
    super.initState();
    _board = SudokuBoard.generate();
  }

  void _onCellTap((int, int) position) {
    final (row, col) = position;
    setState(() {
      if (_selectedRow == row && _selectedCol == col) {
        _selectedRow = null;
        _selectedCol = null;
      } else {
        _selectedRow = row;
        _selectedCol = col;
      }
    });
  }

  void _onNumberTap(int number) {
    if (_selectedRow == null || _selectedCol == null) return;
    setState(() {
      _board.setCell(_selectedRow!, _selectedCol!, number);
      if (_board.isSolved) _showVictoryDialog();
    });
  }

  void _onErase() {
    if (_selectedRow == null || _selectedCol == null) return;
    setState(() {
      _board.clearCell(_selectedRow!, _selectedCol!);
    });
  }

  void _newGame() {
    setState(() {
      _board = SudokuBoard.generate();
      _selectedRow = null;
      _selectedCol = null;
    });
  }

  void _showVictoryDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('🎉 Congratulations!'),
        content: const Text('You solved the puzzle!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _newGame();
            },
            child: const Text('New Game'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sudoku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'New Game',
            onPressed: _newGame,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              SudokuGrid(
                board: _board,
                selectedRow: _selectedRow,
                selectedCol: _selectedCol,
                onCellTap: _onCellTap,
              ),
              const SizedBox(height: 24),
              NumberPad(
                onNumberTap: _onNumberTap,
                onErase: _onErase,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
