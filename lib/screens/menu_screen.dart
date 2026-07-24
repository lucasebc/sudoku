import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/difficulty.dart';
import '../models/sudoku_board.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';

/// Entry screen with Play and How to play actions.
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

  Future<void> _openDifficultyPicker() async {
    if (_generating) return;
    final difficulty = await showModalBottomSheet<Difficulty>(
      context: context,
      showDragHandle: true,
      builder: (context) => const _DifficultyPickerSheet(),
    );
    if (difficulty == null || !mounted) return;
    await _startGame(difficulty);
  }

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
                  Text('Gerando puzzle…'),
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
        const SnackBar(
          content: Text('Não foi possível gerar o puzzle. Tente de novo.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  void _openHowToPlay() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const HowToPlayScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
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
                  tooltip: isDark ? 'Tema claro' : 'Tema escuro',
                  onPressed: _generating ? null : widget.onToggleTheme,
                  icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                ),
              ),
              const Spacer(),
              Text(
                'Sudoku',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Desafie a lógica. Complete a grade.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 48),
              FilledButton(
                onPressed: _generating ? null : _openDifficultyPicker,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(
                  'Jogar',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _generating ? null : _openHowToPlay,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(
                  'Como jogar',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyPickerSheet extends StatelessWidget {
  const _DifficultyPickerSheet();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Escolha a dificuldade',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'O puzzle será gerado em seguida.',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final difficulty in Difficulty.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FilledButton.tonal(
                  onPressed: () => Navigator.pop(context, difficulty),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    difficulty.label,
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
