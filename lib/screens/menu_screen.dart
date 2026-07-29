import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_labels.dart';
import '../models/difficulty.dart';
import '../models/sudoku_board.dart';
import 'game_screen.dart';
import 'game_history_screen.dart';
import 'how_to_play_screen.dart';

/// Entry screen with Play and How to play actions.
class MenuScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;
  final Locale locale;
  final ValueChanged<Locale> onLocaleChanged;

  const MenuScreen({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
    required this.locale,
    required this.onLocaleChanged,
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
    final l10n = AppLocalizations.of(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.menuGeneratingPuzzle),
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
        SnackBar(content: Text(l10n.menuGenerateFailed)),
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

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const GameHistoryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final isDark = widget.themeMode == ThemeMode.dark;
    final isPt = widget.locale.languageCode == 'pt';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'en',
                        label: Text(l10n.menuLangEn),
                      ),
                      ButtonSegment(
                        value: 'pt',
                        label: Text(l10n.menuLangPt),
                      ),
                    ],
                    selected: {isPt ? 'pt' : 'en'},
                    onSelectionChanged: _generating
                        ? null
                        : (selection) {
                            final code = selection.first;
                            widget.onLocaleChanged(Locale(code));
                          },
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: isDark ? l10n.menuThemeLight : l10n.menuThemeDark,
                    onPressed: _generating ? null : widget.onToggleTheme,
                    icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                l10n.appTitle,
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
                l10n.menuTagline,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 48),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.8,
                children: [
                  FilledButton(
                    onPressed: _generating ? null : _openDifficultyPicker,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      l10n.menuPlay,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _generating ? null : _openHowToPlay,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      l10n.menuHowToPlay,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _generating ? null : _openHistory,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.history),
                    label: Text(
                      l10n.menuHistory,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox.shrink(),
                ],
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
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.menuChooseDifficulty,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.menuPuzzleGeneratingHint,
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
                    difficultyLabel(l10n, difficulty),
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
