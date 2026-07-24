import 'app_localizations.dart';

import '../models/difficulty.dart';
import '../sudoku/hint_engine.dart';
import '../sudoku/solving_technique.dart';

String difficultyLabel(AppLocalizations l10n, Difficulty difficulty) {
  return switch (difficulty) {
    Difficulty.easy => l10n.difficultyEasy,
    Difficulty.medium => l10n.difficultyMedium,
    Difficulty.hard => l10n.difficultyHard,
    Difficulty.expert => l10n.difficultyExpert,
    Difficulty.extreme => l10n.difficultyExtreme,
  };
}

String techniqueLabel(AppLocalizations l10n, SolvingTechnique technique) {
  return switch (technique) {
    SolvingTechnique.nakedSingle => l10n.techniqueNakedSingle,
    SolvingTechnique.hiddenSingle => l10n.techniqueHiddenSingle,
    SolvingTechnique.nakedPair => l10n.techniqueNakedPair,
    SolvingTechnique.hiddenPair => l10n.techniqueHiddenPair,
    SolvingTechnique.pointingPair => l10n.techniquePointingPair,
    SolvingTechnique.claimingPair => l10n.techniqueClaimingPair,
    SolvingTechnique.nakedTriple => l10n.techniqueNakedTriple,
    SolvingTechnique.hiddenTriple => l10n.techniqueHiddenTriple,
    SolvingTechnique.xWing => l10n.techniqueXWing,
    SolvingTechnique.swordfish => l10n.techniqueSwordfish,
    SolvingTechnique.xyWing => l10n.techniqueXyWing,
    SolvingTechnique.xyChain => l10n.techniqueXyChain,
    SolvingTechnique.coloring => l10n.techniqueColoring,
    SolvingTechnique.aic => l10n.techniqueAic,
  };
}

String hintDescription(AppLocalizations l10n, HintPlacement hint) {
  final row = hint.row + 1;
  final col = hint.col + 1;
  final value = hint.value;

  return switch (hint.technique) {
    SolvingTechnique.nakedSingle =>
      l10n.hintNakedSingle(row, col, value),
    SolvingTechnique.hiddenSingle => switch (hint.unit) {
        HintUnit.row => l10n.hintHiddenSingleRow(row, col, value),
        HintUnit.column => l10n.hintHiddenSingleCol(row, col, value),
        HintUnit.box => l10n.hintHiddenSingleBox(row, col, value),
        HintUnit.cell => l10n.hintHiddenSingleCell(row, col, value),
      },
    SolvingTechnique.nakedPair => l10n.hintNakedPair(row, col, value),
    SolvingTechnique.hiddenPair => l10n.hintHiddenPair(row, col, value),
    SolvingTechnique.pointingPair => l10n.hintPointingPair(row, col, value),
    SolvingTechnique.claimingPair => l10n.hintClaimingPair(row, col, value),
    SolvingTechnique.nakedTriple => l10n.hintNakedTriple(row, col, value),
    SolvingTechnique.hiddenTriple => l10n.hintHiddenTriple(row, col, value),
    SolvingTechnique.xWing => l10n.hintXWing(row, col, value),
    SolvingTechnique.swordfish => l10n.hintSwordfish(row, col, value),
    SolvingTechnique.xyWing => l10n.hintXyWing(row, col, value),
    SolvingTechnique.xyChain => l10n.hintXyChain(row, col, value),
    SolvingTechnique.coloring => l10n.hintColoring(row, col, value),
    SolvingTechnique.aic => l10n.hintAic(row, col, value),
  };
}
