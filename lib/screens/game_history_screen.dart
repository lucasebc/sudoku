import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n_labels.dart';
import '../models/game_history.dart';
import '../utils/game_history_store.dart';

class GameHistoryScreen extends StatefulWidget {
  final int? focusPlayedAtMs;

  const GameHistoryScreen({
    super.key,
    this.focusPlayedAtMs,
  });

  @override
  State<GameHistoryScreen> createState() => _GameHistoryScreenState();
}

class _GameHistoryScreenState extends State<GameHistoryScreen> {
  List<GameHistoryEntry> _entries = const [];
  bool _loading = true;
  int? _focusedIndex;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await GameHistoryStore.loadHistory();
    var focusedIndex = _focusedIndex;
    final focusPlayedAtMs = widget.focusPlayedAtMs;
    if (focusPlayedAtMs != null) {
      focusedIndex = items.indexWhere(
        (item) => item.playedAt.millisecondsSinceEpoch == focusPlayedAtMs,
      );
      if (focusedIndex < 0 && items.isNotEmpty) {
        focusedIndex = 0;
      }
    }
    if (!mounted) return;
    setState(() {
      _entries = items;
      _focusedIndex = focusedIndex;
      _loading = false;
    });
  }

  String _formatElapsed(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  String _formatPlayedAt(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString();
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$day/$month/$year $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyTitle),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(
                  child: Text(
                    l10n.historyEmpty,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemBuilder: (context, index) {
                    final item = _entries[index];
                    final result = item.result;
                    final expanded = _focusedIndex == index;
                    return Card(
                      child: ExpansionTile(
                        key: ValueKey(item.playedAt.millisecondsSinceEpoch),
                        initiallyExpanded: expanded,
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        title: Text(
                          '${l10n.historyScore}: ${result.score}',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${difficultyLabel(l10n, result.difficulty)} • ${l10n.historyTime}: ${_formatElapsed(result.elapsed)}',
                          style: GoogleFonts.outfit(
                            fontSize: 13,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 2, 16, 14),
                        children: [
                          _MetaLine(
                            label: l10n.historyPlayedAt,
                            value: _formatPlayedAt(item.playedAt),
                          ),
                          _MetaLine(
                            label: l10n.historyDifficulty,
                            value: difficultyLabel(l10n, result.difficulty),
                          ),
                          _MetaLine(
                            label: l10n.historyScore,
                            value: '${result.score}',
                          ),
                          _MetaLine(
                            label: l10n.historyTime,
                            value: _formatElapsed(result.elapsed),
                          ),
                          _MetaLine(
                            label: l10n.historyMistakes,
                            value: '${result.mistakes}',
                          ),
                          _MetaLine(
                            label: l10n.summaryMaxCombo,
                            value: '${result.maxCombo}',
                          ),
                          _MetaLine(
                            label: l10n.summaryEfficiency,
                            value: result.efficiencyLabel,
                          ),
                          _MetaLine(
                            label: l10n.historyBonuses,
                            value:
                                '${result.completionBonus + result.efficiencyBonus + result.noNotesBonus + result.timeBonus}',
                          ),
                          if (result.completionBonus > 0)
                            _MetaLine(
                              label: l10n.summaryCompletion,
                              value: '${result.completionBonus}',
                            ),
                          if (result.noNotesBonus > 0)
                            _MetaLine(
                              label: l10n.summaryNoNotes,
                              value: '${result.noNotesBonus}',
                            ),
                          if (result.efficiencyBonus > 0)
                            _MetaLine(
                              label: l10n.summaryEfficiency,
                              value: '${result.efficiencyBonus}',
                            ),
                          if (result.timeBonus > 0)
                            _MetaLine(
                              label: l10n.summaryTime,
                              value: '${result.timeBonus}',
                            ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${l10n.historyMoves}: ${item.moves.length}',
                              style: GoogleFonts.outfit(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (item.moves.isEmpty)
                            Text(
                              '- ${l10n.historyMove} -',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: colors.onSurfaceVariant,
                              ),
                            )
                          else
                            for (var i = 0; i < item.moves.length; i++)
                              _HistoryEventListItem(
                                index: i + 1,
                                move: item.moves[i],
                              ),
                        ],
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemCount: _entries.length,
                ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  final String label;
  final String value;

  const _MetaLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              '$label:',
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: colors.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryEventListItem extends StatelessWidget {
  final int index;
  final GameMoveRecord move;

  const _HistoryEventListItem({
    required this.index,
    required this.move,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final style = _eventStyle(colors, move.source);
    final sourceLabel = switch (move.source) {
      MoveSource.manual => l10n.historyMoveManual,
      MoveSource.hint => l10n.historyMoveHint,
      MoveSource.wrong => l10n.historyMoveWrong,
      MoveSource.bonusRowCompletion => l10n.historyBonusRowCompletion,
      MoveSource.bonusColCompletion => l10n.historyBonusColCompletion,
      MoveSource.bonusBoxCompletion => l10n.historyBonusBoxCompletion,
      MoveSource.bonusCompletion => l10n.historyBonusCompletion,
      MoveSource.bonusNoNotes => l10n.historyBonusNoNotes,
      MoveSource.bonusEfficiency => l10n.historyBonusEfficiency,
      MoveSource.bonusTime => l10n.historyBonusTime,
    };
    final hasCellData =
        move.row != null && move.col != null && move.value != null;
    final pointsSign = move.pointsGained > 0 ? '+' : '';
    final cellLabel = hasCellData
        ? 'R${move.row! + 1} C${move.col! + 1} = ${move.value}'
        : null;
    final hintLabel = (move.source == MoveSource.hint &&
            move.hintText != null &&
            move.hintText!.trim().isNotEmpty)
        ? move.hintText!.trim()
        : null;
    final detailParts = <String>[
      '${l10n.historyPoints}: $pointsSign${move.pointsGained}',
      '${l10n.historyRunningScore}: ${move.runningScore}',
      '${l10n.historyCombo}: ${move.combo}',
    ];

    return SizedBox(
      width: double.infinity,
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: style.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(style.icon, size: 18, color: style.iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.historyMove} $index • $sourceLabel',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  if (move.hintTitle != null &&
                      move.hintTitle!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      move.hintTitle!,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (cellLabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      cellLabel,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (hintLabel != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      hintLabel,
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        height: 1.3,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    detailParts.join(' • '),
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _HistoryEventStyle _eventStyle(ColorScheme colors, MoveSource source) {
    switch (source) {
      case MoveSource.manual:
        return _HistoryEventStyle(
          icon: Icons.edit_outlined,
          iconColor: colors.primary,
          background: colors.surfaceContainerHighest.withOpacity(0.35),
          border: colors.outlineVariant,
        );
      case MoveSource.hint:
        return _HistoryEventStyle(
          icon: Icons.lightbulb_outline,
          iconColor: colors.tertiary,
          background: colors.tertiaryContainer.withOpacity(0.32),
          border: colors.tertiary.withOpacity(0.45),
        );
      case MoveSource.wrong:
        return _HistoryEventStyle(
          icon: Icons.close_rounded,
          iconColor: colors.error,
          background: colors.errorContainer.withOpacity(0.3),
          border: colors.error.withOpacity(0.4),
        );
      case MoveSource.bonusRowCompletion:
      case MoveSource.bonusColCompletion:
      case MoveSource.bonusBoxCompletion:
      case MoveSource.bonusCompletion:
      case MoveSource.bonusNoNotes:
      case MoveSource.bonusEfficiency:
      case MoveSource.bonusTime:
        return _HistoryEventStyle(
          icon: Icons.stars_outlined,
          iconColor: colors.secondary,
          background: colors.secondaryContainer.withOpacity(0.3),
          border: colors.secondary.withOpacity(0.35),
        );
    }
  }
}

class _HistoryEventStyle {
  final IconData icon;
  final Color iconColor;
  final Color background;
  final Color border;

  const _HistoryEventStyle({
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.border,
  });
}
