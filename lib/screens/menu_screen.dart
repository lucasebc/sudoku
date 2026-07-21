import 'package:flutter/material.dart';
import '../models/difficulty.dart';
import '../models/sudoku_board.dart';
import 'game_screen.dart';

/// Entry screen: pick a difficulty and start a game.
class MenuScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const MenuScreen({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _generating = false;

  Future<void> _startGame(Difficulty difficulty) async {
    if (_generating) return;
    setState(() => _generating = true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Generating puzzle…'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      final board = await SudokuBoard.generateAsync(difficulty: difficulty);
      if (!mounted) return;
      Navigator.of(context).pop(); // loading
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GameScreen(
            difficulty: difficulty,
            initialBoard: board,
          ),
        ),
      );
    } catch (error, stack) {
      debugPrint('Puzzle generation failed: $error\n$stack');
      if (!mounted) return;
      Navigator.of(context).pop(); // loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not generate puzzle. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = widget.themeMode == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton.filledTonal(
                  tooltip: isDark ? 'Light theme' : 'Dark theme',
                  onPressed: _generating ? null : widget.onToggleTheme,
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                ),
              ),
              const Spacer(),
              Text(
                'Sudoku',
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose a difficulty',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 40),
              for (final difficulty in Difficulty.values) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton(
                    onPressed:
                        _generating ? null : () => _startGame(difficulty),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      difficulty.label,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
