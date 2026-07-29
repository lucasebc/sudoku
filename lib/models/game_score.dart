import 'dart:math' as math;

import 'difficulty.dart';
import 'sudoku_board.dart';

/// Result of awarding points for a single correct placement.
class ScoreAward {
  final int points;
  final int basePoints;
  final int rowBonusPoints;
  final int colBonusPoints;
  final int boxBonusPoints;
  final int combo;
  final bool completedRow;
  final bool completedCol;
  final bool completedBox;

  const ScoreAward({
    required this.points,
    required this.basePoints,
    required this.rowBonusPoints,
    required this.colBonusPoints,
    required this.boxBonusPoints,
    required this.combo,
    this.completedRow = false,
    this.completedCol = false,
    this.completedBox = false,
  });
}

/// Immutable snapshot shown on the post-game summary screen.
class GameResult {
  final Difficulty difficulty;
  final int score;
  final Duration elapsed;
  final int mistakes;
  final int maxCombo;
  final int correctFills;
  final bool usedNotes;
  final bool usedHint;
  final int noNotesBonus;
  final int efficiencyBonus;
  final int timeBonus;
  final int completionBonus;
  final double efficiency;

  const GameResult({
    required this.difficulty,
    required this.score,
    required this.elapsed,
    required this.mistakes,
    required this.maxCombo,
    required this.correctFills,
    required this.usedNotes,
    required this.usedHint,
    required this.noNotesBonus,
    required this.efficiencyBonus,
    required this.timeBonus,
    required this.completionBonus,
    required this.efficiency,
  });

  String get efficiencyLabel {
    final pct = (efficiency * 100).round();
    return '$pct%';
  }
}

/// Tracks player score per Sistema_Pontuacao_Sudoku.md.
///
/// Score only increases. Mistakes reduce future gains via an error onus and
/// reset the combo / streak bonuses.
class GameScore {
  static const int baseCorrect = 100;
  static const int rowBonus = 300;
  static const int colBonus = 300;
  static const int boxBonus = 500;
  static const int completionBonus = 3000;
  static const int noNotesBonus = 1500;
  static const double minErrorOnus = 0.10;

  int score = 0;
  int combo = 0;
  int maxCombo = 0;
  int mistakes = 0;
  int correctFills = 0;
  bool usedNotes = false;
  bool usedHint = false;

  int lastNoNotesBonus = 0;
  int lastEfficiencyBonus = 0;
  int lastTimeBonus = 0;
  int lastCompletionBonus = 0;

  final Set<(int, int)> _scoredCells = {};
  final Set<int> _scoredRows = {};
  final Set<int> _scoredCols = {};
  final Set<(int, int)> _scoredBoxes = {};

  double get errorOnus => math.max(minErrorOnus, 1.0 - mistakes * 0.10);

  static double comboMultiplier(int combo) {
    if (combo >= 40) return 3.0;
    if (combo >= 20) return 2.0;
    if (combo >= 10) return 1.5;
    if (combo >= 5) return 1.2;
    return 1.0;
  }

  void reset() {
    score = 0;
    combo = 0;
    maxCombo = 0;
    mistakes = 0;
    correctFills = 0;
    usedNotes = false;
    usedHint = false;
    lastNoNotesBonus = 0;
    lastEfficiencyBonus = 0;
    lastTimeBonus = 0;
    lastCompletionBonus = 0;
    _scoredCells.clear();
    _scoredRows.clear();
    _scoredCols.clear();
    _scoredBoxes.clear();
  }

  void markNotesUsed() => usedNotes = true;

  void markHintUsed() => usedHint = true;

  /// Registers a mistake: combo resets; future awards use a lower onus.
  void registerMistake() {
    mistakes++;
    combo = 0;
  }

  /// Awards points for a correct fill. Returns null if already scored.
  ScoreAward? registerCorrect({
    required int row,
    required int col,
    required SudokuBoard board,
    required Difficulty difficulty,
    bool fromHint = false,
  }) {
    final pos = (row, col);
    if (_scoredCells.contains(pos)) return null;
    if (!board.isCorrect(row, col)) return null;

    _scoredCells.add(pos);
    correctFills++;

    if (fromHint) {
      usedHint = true;
    } else {
      combo++;
      if (combo > maxCombo) maxCombo = combo;
    }

    final comboMult = fromHint ? 1.0 : comboMultiplier(combo);
    final rawBasePoints = baseCorrect * comboMult;
    var rawRowBonus = 0;
    var rawColBonus = 0;
    var rawBoxBonus = 0;
    var rawTotalPoints = rawBasePoints;

    var completedRow = false;
    var completedCol = false;
    var completedBox = false;

    if (!_scoredRows.contains(row) && _isRowComplete(board, row)) {
      _scoredRows.add(row);
      rawRowBonus = rowBonus;
      rawTotalPoints += rowBonus;
      completedRow = true;
    }
    if (!_scoredCols.contains(col) && _isColComplete(board, col)) {
      _scoredCols.add(col);
      rawColBonus = colBonus;
      rawTotalPoints += colBonus;
      completedCol = true;
    }
    final boxKey = (row ~/ SudokuBoard.boxSize, col ~/ SudokuBoard.boxSize);
    if (!_scoredBoxes.contains(boxKey) && _isBoxComplete(board, row, col)) {
      _scoredBoxes.add(boxKey);
      rawBoxBonus = boxBonus;
      rawTotalPoints += boxBonus;
      completedBox = true;
    }

    final awardedTotal = _applyGlobalMultipliers(rawTotalPoints, difficulty);
    final awardedRowBonus = rawRowBonus > 0
        ? _applyGlobalMultipliers(rawRowBonus.toDouble(), difficulty)
        : 0;
    final awardedColBonus = rawColBonus > 0
        ? _applyGlobalMultipliers(rawColBonus.toDouble(), difficulty)
        : 0;
    final awardedBoxBonus = rawBoxBonus > 0
        ? _applyGlobalMultipliers(rawBoxBonus.toDouble(), difficulty)
        : 0;
    final awardedBase =
        awardedTotal - awardedRowBonus - awardedColBonus - awardedBoxBonus;

    score += awardedTotal;

    return ScoreAward(
      points: awardedTotal,
      basePoints: awardedBase,
      rowBonusPoints: awardedRowBonus,
      colBonusPoints: awardedColBonus,
      boxBonusPoints: awardedBoxBonus,
      combo: combo,
      completedRow: completedRow,
      completedCol: completedCol,
      completedBox: completedBox,
    );
  }

  /// Applies completion / quality / time bonuses once the puzzle is solved.
  void applyCompletionBonuses({
    required Difficulty difficulty,
    required Duration elapsed,
  }) {
    lastCompletionBonus =
        _applyGlobalMultipliers(completionBonus.toDouble(), difficulty);

    lastNoNotesBonus = usedNotes
        ? 0
        : _applyGlobalMultipliers(noNotesBonus.toDouble(), difficulty);

    lastEfficiencyBonus =
        _applyGlobalMultipliers(_efficiencyBonus().toDouble(), difficulty);

    lastTimeBonus = _applyGlobalMultipliers(
      _timeBonus(difficulty, elapsed).toDouble(),
      difficulty,
    );

    score += lastCompletionBonus +
        lastNoNotesBonus +
        lastEfficiencyBonus +
        lastTimeBonus;
  }

  GameResult toResult({
    required Difficulty difficulty,
    required Duration elapsed,
  }) {
    return GameResult(
      difficulty: difficulty,
      score: score,
      elapsed: elapsed,
      mistakes: mistakes,
      maxCombo: maxCombo,
      correctFills: correctFills,
      usedNotes: usedNotes,
      usedHint: usedHint,
      noNotesBonus: lastNoNotesBonus,
      efficiencyBonus: lastEfficiencyBonus,
      timeBonus: lastTimeBonus,
      completionBonus: lastCompletionBonus,
      efficiency: _efficiencyRatio(),
    );
  }

  int _applyGlobalMultipliers(double raw, Difficulty difficulty) {
    final scaled = raw * errorOnus * difficulty.scoreMultiplier;
    return scaled.round();
  }

  double _efficiencyRatio() {
    final total = correctFills + mistakes;
    if (total == 0) return 1;
    return correctFills / total;
  }

  int _efficiencyBonus() {
    final ratio = _efficiencyRatio();
    if (mistakes == 0) return 1000;
    if (ratio >= 0.9) return 500;
    if (ratio >= 0.75) return 250;
    return 0;
  }

  int _timeBonus(Difficulty difficulty, Duration elapsed) {
    final seconds = elapsed.inSeconds;
    final (fast, mid, slow) = switch (difficulty) {
      Difficulty.easy => (5 * 60, 8 * 60, 12 * 60),
      Difficulty.medium => (8 * 60, 12 * 60, 18 * 60),
      Difficulty.hard => (12 * 60, 20 * 60, 30 * 60),
      Difficulty.expert => (20 * 60, 35 * 60, 50 * 60),
      Difficulty.extreme => (30 * 60, 50 * 60, 75 * 60),
    };
    if (seconds <= fast) return 800;
    if (seconds <= mid) return 400;
    if (seconds <= slow) return 200;
    return 0;
  }

  static bool _isRowComplete(SudokuBoard board, int row) {
    for (var col = 0; col < SudokuBoard.size; col++) {
      if (board.cells[row][col].value != board.solution[row][col]) {
        return false;
      }
    }
    return true;
  }

  static bool _isColComplete(SudokuBoard board, int col) {
    for (var row = 0; row < SudokuBoard.size; row++) {
      if (board.cells[row][col].value != board.solution[row][col]) {
        return false;
      }
    }
    return true;
  }

  static bool _isBoxComplete(SudokuBoard board, int row, int col) {
    final boxRow = (row ~/ SudokuBoard.boxSize) * SudokuBoard.boxSize;
    final boxCol = (col ~/ SudokuBoard.boxSize) * SudokuBoard.boxSize;
    for (var r = boxRow; r < boxRow + SudokuBoard.boxSize; r++) {
      for (var c = boxCol; c < boxCol + SudokuBoard.boxSize; c++) {
        if (board.cells[r][c].value != board.solution[r][c]) {
          return false;
        }
      }
    }
    return true;
  }
}
