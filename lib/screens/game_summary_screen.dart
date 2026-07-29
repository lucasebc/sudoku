import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../config/app_links.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_labels.dart';
import '../models/game_score.dart';
import '../utils/app_share.dart';
import 'game_history_screen.dart';

/// Post-game summary with stats and share image.
class GameSummaryScreen extends StatefulWidget {
  final GameResult result;
  final int? focusedHistoryPlayedAtMs;
  final VoidCallback onNextGame;
  final VoidCallback onBackToMenu;

  const GameSummaryScreen({
    super.key,
    required this.result,
    this.focusedHistoryPlayedAtMs,
    required this.onNextGame,
    required this.onBackToMenu,
  });

  @override
  State<GameSummaryScreen> createState() => _GameSummaryScreenState();
}

class _GameSummaryScreenState extends State<GameSummaryScreen> {
  final GlobalKey _shareCardKey = GlobalKey();
  bool _sharing = false;

  GameResult get result => widget.result;

  String _formatElapsed(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  Future<void> _share(BuildContext context) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary = _shareCardKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final opened =
          await AppShare.shareImagePng(byteData.buffer.asUint8List());
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).summaryShareFailedSheet),
          ),
        );
      }
    } catch (error, stack) {
      debugPrint('Share image failed: $error\n$stack');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).summaryShareFailedImage),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameHistoryScreen(
          focusPlayedAtMs: widget.focusedHistoryPlayedAtMs,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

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
                l10n.summaryComplete,
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                difficultyLabel(l10n, result.difficulty),
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: Stack(
                  children: [
                    // Painted off-screen so RepaintBoundary can capture a PNG.
                    Positioned(
                      left: -10000,
                      top: 0,
                      child: RepaintBoundary(
                        key: _shareCardKey,
                        child: _ShareResultCard(
                          result: result,
                          elapsedLabel: _formatElapsed(result.elapsed),
                        ),
                      ),
                    ),
                    ListView(
                      children: [
                        _ScoreHero(score: result.score),
                        const SizedBox(height: 20),
                        _StatGrid(
                          items: [
                            _StatData(
                              l10n.summaryTime,
                              _formatElapsed(result.elapsed),
                            ),
                            _StatData(
                              l10n.summaryErrors,
                              '${result.mistakes}',
                            ),
                            _StatData(
                              l10n.summaryMaxCombo,
                              '${result.maxCombo}',
                            ),
                            _StatData(
                              l10n.summaryEfficiency,
                              result.efficiencyLabel,
                            ),
                          ],
                        ),
                        if (result.completionBonus > 0 ||
                            result.noNotesBonus > 0 ||
                            result.efficiencyBonus > 0 ||
                            result.timeBonus > 0) ...[
                          const SizedBox(height: 20),
                          Text(
                            l10n.summaryBonuses,
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (result.completionBonus > 0)
                            _BonusRow(
                              label: l10n.summaryCompletion,
                              value: result.completionBonus,
                            ),
                          if (result.noNotesBonus > 0)
                            _BonusRow(
                              label: l10n.summaryNoNotes,
                              value: result.noNotesBonus,
                            ),
                          if (result.efficiencyBonus > 0)
                            _BonusRow(
                              label: l10n.summaryEfficiency,
                              value: result.efficiencyBonus,
                            ),
                          if (result.timeBonus > 0)
                            _BonusRow(
                              label: l10n.summaryTime,
                              value: result.timeBonus,
                            ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.8,
                children: [
                  FilledButton.icon(
                    onPressed: _sharing ? null : () => _share(context),
                    icon: _sharing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.share_outlined),
                    label: Text(
                      _sharing ? l10n.summarySharePreparing : l10n.summaryShare,
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: widget.onNextGame,
                    child: Text(l10n.summaryNextGame),
                  ),
                  OutlinedButton.icon(
                    onPressed: _openHistory,
                    icon: const Icon(Icons.history),
                    label: Text(l10n.summaryHistory),
                  ),
                  OutlinedButton.icon(
                    onPressed: widget.onBackToMenu,
                    icon: const Icon(Icons.home_outlined),
                    label: Text(l10n.summaryBackToMenu),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareResultCard extends StatelessWidget {
  final GameResult result;
  final String elapsedLabel;

  const _ShareResultCard({
    required this.result,
    required this.elapsedLabel,
  });

  @override
  Widget build(BuildContext context) {
    const width = 360.0;
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: colors.surface,
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.appTitle,
              style: GoogleFonts.outfit(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              difficultyLabel(l10n, result.difficulty),
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '${result.score}',
              style: GoogleFonts.outfit(
                fontSize: 48,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
                height: 1,
              ),
            ),
            Text(
              l10n.summaryPoints,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _ShareStat(
                    label: l10n.summaryTime,
                    value: elapsedLabel,
                  ),
                ),
                Expanded(
                  child: _ShareStat(
                    label: l10n.summaryErrors,
                    value: '${result.mistakes}',
                  ),
                ),
                Expanded(
                  child: _ShareStat(
                    label: l10n.summaryCombo,
                    value: '${result.maxCombo}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            QrImageView(
              data: AppLinks.downloadUrl,
              size: 112,
              backgroundColor: colors.surface,
              eyeStyle: QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: colors.onSurface,
              ),
              dataModuleStyle: QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.summaryScanDownload,
              style: GoogleFonts.outfit(
                fontSize: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareStat extends StatelessWidget {
  final String label;
  final String value;

  const _ShareStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 11,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
        ),
      ],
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
            AppLocalizations.of(context).summaryScore,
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
