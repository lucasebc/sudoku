/// Puzzle difficulty levels mapped to how many clues remain on the board.
enum Difficulty {
  easy(label: 'Easy', clues: 40, allowedMistakes: 4),
  medium(label: 'Medium', clues: 32, allowedMistakes: 2),
  hard(label: 'Hard', clues: 26, allowedMistakes: 2),
  expert(label: 'Expert', clues: 22, allowedMistakes: 0);

  const Difficulty({
    required this.label,
    required this.clues,
    required this.allowedMistakes,
  });

  final String label;
  final int clues;

  /// How many mistakes are allowed before the continue prompt.
  final int allowedMistakes;

  /// Mistake count that triggers the continue popup.
  int get continuePromptAt => allowedMistakes + 1;
}
