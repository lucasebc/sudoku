import 'difficulty.dart';
import 'game_score.dart';

/// Source of a scoring move stored in history.
enum MoveSource {
  manual,
  hint,
  wrong,
  bonusRowCompletion,
  bonusColCompletion,
  bonusBoxCompletion,
  bonusCompletion,
  bonusNoNotes,
  bonusEfficiency,
  bonusTime,
}

class GameMoveRecord {
  final int? row;
  final int? col;
  final int? value;
  final int pointsGained;
  final int runningScore;
  final int combo;
  final MoveSource source;
  final String? hintTitle;
  final String? hintText;

  const GameMoveRecord({
    this.row,
    this.col,
    this.value,
    required this.pointsGained,
    required this.runningScore,
    required this.combo,
    required this.source,
    this.hintTitle,
    this.hintText,
  });

  Map<String, Object> toJson() => {
        if (row != null) 'row': row!,
        if (col != null) 'col': col!,
        if (value != null) 'value': value!,
        'pointsGained': pointsGained,
        'runningScore': runningScore,
        'combo': combo,
        'source': source.name,
        if (hintTitle != null) 'hintTitle': hintTitle!,
        if (hintText != null) 'hintText': hintText!,
      };

  factory GameMoveRecord.fromJson(Map<String, dynamic> json) {
    final sourceName = (json['source'] as String?) ?? MoveSource.manual.name;
    return GameMoveRecord(
      row: (json['row'] as num?)?.toInt(),
      col: (json['col'] as num?)?.toInt(),
      value: (json['value'] as num?)?.toInt(),
      pointsGained: (json['pointsGained'] as num?)?.toInt() ?? 0,
      runningScore: (json['runningScore'] as num?)?.toInt() ?? 0,
      combo: (json['combo'] as num?)?.toInt() ?? 0,
      hintTitle: json['hintTitle'] as String?,
      hintText: json['hintText'] as String?,
      source: MoveSource.values.firstWhere(
        (item) => item.name == sourceName,
        orElse: () => MoveSource.manual,
      ),
    );
  }
}

class GameHistoryEntry {
  final DateTime playedAt;
  final GameResult result;
  final List<GameMoveRecord> moves;

  const GameHistoryEntry({
    required this.playedAt,
    required this.result,
    required this.moves,
  });

  Map<String, Object> toJson() => {
        'playedAtMs': playedAt.millisecondsSinceEpoch,
        'result': {
          'difficulty': result.difficulty.name,
          'score': result.score,
          'elapsedMs': result.elapsed.inMilliseconds,
          'mistakes': result.mistakes,
          'maxCombo': result.maxCombo,
          'correctFills': result.correctFills,
          'usedNotes': result.usedNotes,
          'usedHint': result.usedHint,
          'noNotesBonus': result.noNotesBonus,
          'efficiencyBonus': result.efficiencyBonus,
          'timeBonus': result.timeBonus,
          'completionBonus': result.completionBonus,
          'efficiency': result.efficiency,
        },
        'moves': [for (final move in moves) move.toJson()],
      };

  factory GameHistoryEntry.fromJson(Map<String, dynamic> json) {
    final resultRaw = json['result'] as Map<String, dynamic>? ?? const {};
    final difficultyName =
        (resultRaw['difficulty'] as String?) ?? Difficulty.medium.name;

    final movesRaw = json['moves'] as List<dynamic>? ?? const [];
    final parsedMoves = <GameMoveRecord>[];
    for (final item in movesRaw) {
      if (item is Map<String, dynamic>) {
        parsedMoves.add(GameMoveRecord.fromJson(item));
      }
    }

    return GameHistoryEntry(
      playedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['playedAtMs'] as num?)?.toInt() ?? 0,
      ),
      result: GameResult(
        difficulty: Difficulty.values.firstWhere(
          (item) => item.name == difficultyName,
          orElse: () => Difficulty.medium,
        ),
        score: (resultRaw['score'] as num?)?.toInt() ?? 0,
        elapsed: Duration(
          milliseconds: (resultRaw['elapsedMs'] as num?)?.toInt() ?? 0,
        ),
        mistakes: (resultRaw['mistakes'] as num?)?.toInt() ?? 0,
        maxCombo: (resultRaw['maxCombo'] as num?)?.toInt() ?? 0,
        correctFills: (resultRaw['correctFills'] as num?)?.toInt() ?? 0,
        usedNotes: resultRaw['usedNotes'] as bool? ?? false,
        usedHint: resultRaw['usedHint'] as bool? ?? false,
        noNotesBonus: (resultRaw['noNotesBonus'] as num?)?.toInt() ?? 0,
        efficiencyBonus: (resultRaw['efficiencyBonus'] as num?)?.toInt() ?? 0,
        timeBonus: (resultRaw['timeBonus'] as num?)?.toInt() ?? 0,
        completionBonus: (resultRaw['completionBonus'] as num?)?.toInt() ?? 0,
        efficiency: (resultRaw['efficiency'] as num?)?.toDouble() ?? 0,
      ),
      moves: parsedMoves,
    );
  }
}
