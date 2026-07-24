// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Sudoku';

  @override
  String get menuTagline => 'Challenge your logic. Complete the grid.';

  @override
  String get menuPlay => 'Play';

  @override
  String get menuHowToPlay => 'How to play';

  @override
  String get menuThemeLight => 'Light theme';

  @override
  String get menuThemeDark => 'Dark theme';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuLangEn => 'EN';

  @override
  String get menuLangPt => 'PT';

  @override
  String get menuChooseDifficulty => 'Choose difficulty';

  @override
  String get menuPuzzleGeneratingHint => 'The puzzle will be generated next.';

  @override
  String get menuGeneratingPuzzle => 'Generating puzzle…';

  @override
  String get menuGenerateFailed => 'Could not generate puzzle. Try again.';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyExpert => 'Expert';

  @override
  String get difficultyExtreme => 'Extreme';

  @override
  String get howToTitle => 'How to play';

  @override
  String get howToWhatIsTitle => 'What is Sudoku?';

  @override
  String get howToWhatIsBody =>
      'Sudoku is a logic puzzle on a 9×9 grid divided into nine 3×3 boxes.';

  @override
  String get howToObjective => 'Goal:';

  @override
  String get howToBulletFill => 'Fill every cell with the numbers 1 through 9.';

  @override
  String get howToBulletRow =>
      'Each row must contain every number from 1 to 9 with no repeats.';

  @override
  String get howToBulletCol =>
      'Each column must contain every number from 1 to 9 with no repeats.';

  @override
  String get howToBulletBox =>
      'Each 3×3 box must contain every number from 1 to 9 with no repeats.';

  @override
  String get howToHowTitle => 'How to play';

  @override
  String get howToStep1 => 'Pick an empty cell.';

  @override
  String get howToStep2 => 'Look at its row, column, and box.';

  @override
  String get howToStep3 => 'Enter only a number that does not break the rules.';

  @override
  String get howToStep4 => 'Use notes when more than one possibility remains.';

  @override
  String get howToStep5 => 'Keep going until the whole grid is complete.';

  @override
  String get howToNotesTitle => 'Notes';

  @override
  String get howToNotesBody =>
      'Notes show every candidate digit for a cell and help you apply solving techniques.';

  @override
  String get gameGenerating => 'Generating puzzle…';

  @override
  String get gameGenerateFailed => 'Could not generate puzzle. Try again.';

  @override
  String get gameTooManyMistakesTitle => 'Too many mistakes';

  @override
  String gameTooManyMistakesMessage(int mistakes, String difficulty) {
    return 'You reached $mistakes mistakes on $difficulty. Do you want to continue playing?';
  }

  @override
  String get gameContinue => 'Continue';

  @override
  String get gameResetTitle => 'Reset puzzle?';

  @override
  String get gameResetMessage =>
      'This will clear all your answers and notes on this puzzle.';

  @override
  String get gameReset => 'Reset';

  @override
  String gameNoHintsLeft(int used, int limit) {
    return 'No hints left ($used/$limit).';
  }

  @override
  String get gameNoHintAvailable => 'No hint available right now.';

  @override
  String get gameLeaveTitle => 'Back to menu?';

  @override
  String get gameLeaveMessage =>
      'Your current progress on this puzzle will be lost.';

  @override
  String get gameLeave => 'Leave';

  @override
  String get gameCancel => 'Cancel';

  @override
  String get gameHint => 'Hint';

  @override
  String gameHintWithCount(int remaining) {
    return 'Hint ($remaining)';
  }

  @override
  String get gameHintDismiss => 'Dismiss';

  @override
  String gameHintLeftAfter(int remaining, int limit) {
    return 'Left after: $remaining/$limit';
  }

  @override
  String get gameGotIt => 'Got it';

  @override
  String get gamePaused => 'Paused';

  @override
  String get gameTapPlay => 'Tap play to continue';

  @override
  String get gameDiff => 'Diff';

  @override
  String get gameTime => 'Time';

  @override
  String get gameScore => 'Score';

  @override
  String get gameErrors => 'Errors';

  @override
  String get gameMenu => 'Menu';

  @override
  String gameHintTechniqueValue(String technique, int value) {
    return '$technique · $value';
  }

  @override
  String get summaryComplete => 'Puzzle complete';

  @override
  String get summaryTime => 'Time';

  @override
  String get summaryErrors => 'Errors';

  @override
  String get summaryMaxCombo => 'Max combo';

  @override
  String get summaryEfficiency => 'Efficiency';

  @override
  String get summaryBonuses => 'Bonuses';

  @override
  String get summaryCompletion => 'Completion';

  @override
  String get summaryNoNotes => 'No notes';

  @override
  String get summarySharePreparing => 'Preparing…';

  @override
  String get summaryShare => 'Share';

  @override
  String get summaryNextGame => 'Next Game';

  @override
  String get summaryBackToMenu => 'Back to menu';

  @override
  String get summaryShareFailedSheet => 'Could not open share sheet';

  @override
  String get summaryShareFailedImage => 'Could not share result image';

  @override
  String get summaryPoints => 'points';

  @override
  String get summaryCombo => 'Combo';

  @override
  String get summaryScanDownload => 'Scan to download';

  @override
  String get summaryScore => 'Score';

  @override
  String get techniqueNakedSingle => 'Naked Single';

  @override
  String get techniqueHiddenSingle => 'Hidden Single';

  @override
  String get techniqueNakedPair => 'Naked Pair';

  @override
  String get techniqueHiddenPair => 'Hidden Pair';

  @override
  String get techniquePointingPair => 'Pointing Pair';

  @override
  String get techniqueClaimingPair => 'Claiming Pair';

  @override
  String get techniqueNakedTriple => 'Naked Triple';

  @override
  String get techniqueHiddenTriple => 'Hidden Triple';

  @override
  String get techniqueXWing => 'X-Wing';

  @override
  String get techniqueSwordfish => 'Swordfish';

  @override
  String get techniqueXyWing => 'XY-Wing';

  @override
  String get techniqueXyChain => 'XY-Chain';

  @override
  String get techniqueColoring => 'Coloring';

  @override
  String get techniqueAic => 'AIC';

  @override
  String hintNakedSingle(int row, int col, int value) {
    return 'Looking at row $row, column $col: every other digit is already ruled out by the row, column or box. The only possibility left is $value.';
  }

  @override
  String hintHiddenSingleRow(int row, int col, int value) {
    return 'In row $row, the digit $value can fit in only one empty cell (row $row, column $col). So that cell must be $value.';
  }

  @override
  String hintHiddenSingleCol(int row, int col, int value) {
    return 'In column $col, the digit $value can fit in only one empty cell (row $row, column $col). So that cell must be $value.';
  }

  @override
  String hintHiddenSingleBox(int row, int col, int value) {
    return 'In this 3×3 box, the digit $value can fit in only one empty cell (row $row, column $col). So that cell must be $value.';
  }

  @override
  String hintHiddenSingleCell(int row, int col, int value) {
    return 'The digit $value has only one possible place here (row $row, column $col).';
  }

  @override
  String hintNakedPair(int row, int col, int value) {
    return 'A naked pair elsewhere forces $value into row $row, column $col.';
  }

  @override
  String hintHiddenPair(int row, int col, int value) {
    return 'A hidden pair reduces the options so row $row, column $col must be $value.';
  }

  @override
  String hintPointingPair(int row, int col, int value) {
    return 'A pointing pair in a box eliminates other options, leaving $value at row $row, column $col.';
  }

  @override
  String hintClaimingPair(int row, int col, int value) {
    return 'A claiming pair in a line eliminates other options, leaving $value at row $row, column $col.';
  }

  @override
  String hintNakedTriple(int row, int col, int value) {
    return 'A naked triple clears candidates so row $row, column $col must be $value.';
  }

  @override
  String hintHiddenTriple(int row, int col, int value) {
    return 'A hidden triple clears candidates so row $row, column $col must be $value.';
  }

  @override
  String hintXWing(int row, int col, int value) {
    return 'An X-Wing pattern on this digit leaves $value only at row $row, column $col.';
  }

  @override
  String hintSwordfish(int row, int col, int value) {
    return 'A Swordfish pattern on this digit leaves $value only at row $row, column $col.';
  }

  @override
  String hintXyWing(int row, int col, int value) {
    return 'An XY-Wing elimination leaves $value as the only option at row $row, column $col.';
  }

  @override
  String hintXyChain(int row, int col, int value) {
    return 'An XY-Chain elimination leaves $value as the only option at row $row, column $col.';
  }

  @override
  String hintColoring(int row, int col, int value) {
    return 'Coloring logic eliminates the other candidates, so row $row, column $col is $value.';
  }

  @override
  String hintAic(int row, int col, int value) {
    return 'An alternating inference chain leaves $value at row $row, column $col.';
  }
}
