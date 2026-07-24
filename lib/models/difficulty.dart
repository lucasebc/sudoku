/// Puzzle difficulty levels scored per Sistema_de_Dificuldade_Sudoku.md.
enum Difficulty {
  easy(
    label: 'Easy',
    allowedMistakes: 4,
    hintLimit: 4,
    minScore: 0,
    maxScore: 80,
    minClues: 36,
    maxClues: 40,
  ),
  medium(
    label: 'Medium',
    allowedMistakes: 2,
    hintLimit: 2,
    minScore: 81,
    maxScore: 180,
    minClues: 32,
    maxClues: 35,
  ),
  hard(
    label: 'Hard',
    allowedMistakes: 2,
    hintLimit: 1,
    minScore: 181,
    maxScore: 350,
    minClues: 24,
    maxClues: 31,
  ),
  expert(
    label: 'Expert',
    allowedMistakes: 0,
    hintLimit: 1,
    minScore: 351,
    maxScore: 600,
    minClues: 20,
    maxClues: 23,
  ),
  extreme(
    label: 'Extreme',
    allowedMistakes: 0,
    hintLimit: 0,
    minScore: 601,
    maxScore: null,
    minClues: 17,
    maxClues: 19,
  );

  const Difficulty({
    required this.label,
    required this.allowedMistakes,
    required this.hintLimit,
    required this.minScore,
    required this.maxScore,
    required this.minClues,
    required this.maxClues,
  });

  final String label;
  final int allowedMistakes;
  /// Max hints per puzzle (0 = disabled).
  final int hintLimit;
  final int minScore;
  final int? maxScore;
  final int minClues;
  final int maxClues;

  /// Player-score multiplier from Sistema_Pontuacao_Sudoku.md.
  double get scoreMultiplier => switch (this) {
        Difficulty.easy => 1.0,
        Difficulty.medium => 1.1,
        Difficulty.hard => 1.2,
        Difficulty.expert => 1.3,
        Difficulty.extreme => 1.5,
      };

  /// Mistake count that triggers the continue popup.
  int get continuePromptAt => allowedMistakes + 1;

  /// Target clue count used as a generation midpoint.
  int get clues => ((minClues + maxClues) / 2).round();

  bool containsScore(int score) {
    if (score < minScore) return false;
    final max = maxScore;
    if (max == null) return true;
    return score <= max;
  }

  static Difficulty fromScore(int score) {
    for (final difficulty in Difficulty.values) {
      if (difficulty.containsScore(score)) return difficulty;
    }
    return Difficulty.extreme;
  }
}
