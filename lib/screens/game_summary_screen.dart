import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/game_score.dart';
import '../utils/app_share.dart';

/// Post-game summary with stats and share.
class GameSummaryScreen extends StatelessWidget {
  final GameResult result;
  final VoidCallback onNextGame;
  final VoidCallback onBackToMenu;

  const GameSummaryScreen({
    super.key,
    required this.result,
    required this.onNextGame,
    required this.onBackToMenu,
  });

  String _formatElapsed(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  Future<void> _share(BuildContext context) async {
    final text = StringBuffer()
      ..writeln('Sudoku — ${result.difficulty.label}')
      ..writeln('Score: ${result.score}')
      ..writeln('Time: ${_formatElapsed(result.elapsed)}')
      ..writeln('Errors: ${result.mistakes}')
      ..writeln('Max combo: ${result.maxCombo}')
      ..writeln('Efficiency: ${result.efficiencyLabel}');
    final opened = await AppShare.shareText(text.toString());
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result copied to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Icon(
                Icons.emoji_events_outlined,
                size: 56,
                color: colors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Puzzle complete',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                result.difficulty.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: ListView(
                  children: [
                    _ScoreHero(score: result.score),
                    const SizedBox(height: 20),
                    _StatGrid(
                      items: [
                        _StatData('Time', _formatElapsed(result.elapsed)),
                        _StatData('Errors', '${result.mistakes}'),
                        _StatData('Max combo', '${result.maxCombo}'),
                        _StatData('Efficiency', result.efficiencyLabel),
                      ],
                    ),
                    if (result.completionBonus > 0 ||
                        result.noNotesBonus > 0 ||
                        result.efficiencyBonus > 0 ||
                        result.timeBonus > 0) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Bonuses',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (result.completionBonus > 0)
                        _BonusRow(
                          label: 'Completion',
                          value: result.completionBonus,
                        ),
                      if (result.noNotesBonus > 0)
                        _BonusRow(
                          label: 'No notes',
                          value: result.noNotesBonus,
                        ),
                      if (result.efficiencyBonus > 0)
                        _BonusRow(
                          label: 'Efficiency',
                          value: result.efficiencyBonus,
                        ),
                      if (result.timeBonus > 0)
                        _BonusRow(
                          label: 'Time',
                          value: result.timeBonus,
                        ),
                    ],
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => _share(context),
                icon: const Icon(Icons.share_outlined),
                label: const Text('Share'),
              ),
              const SizedBox(height: 10),
              FilledButton.tonal(
                onPressed: onNextGame,
                child: const Text('Next Game'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: onBackToMenu,
                child: const Text('Back to menu'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreHero extends StatelessWidget {
  final int score;

  const _ScoreHero({required this.score});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: colors.primary.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Score',
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$score',
            style: GoogleFonts.outfit(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              color: colors.primary,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final String label;
  final String value;

  const _StatData(this.label, this.value);
}

class _StatGrid extends StatelessWidget {
  final List<_StatData> items;

  const _StatGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: [
        for (final item in items) _StatTile(item: item),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final _StatData item;

  const _StatTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withOpacity(0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: colors.onSurfaceVariant,
            ),
          ),
          Text(
            item.value,
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _BonusRow extends StatelessWidget {
  final String label;
  final int value;

  const _BonusRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            '+$value',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
