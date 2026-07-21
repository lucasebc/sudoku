/// Solving techniques and their difficulty weights (see Sistema_de_Dificuldade_Sudoku.md).
enum SolvingTechnique {
  nakedSingle(1),
  hiddenSingle(2),
  nakedPair(10),
  hiddenPair(12),
  pointingPair(15),
  claimingPair(18),
  nakedTriple(25),
  hiddenTriple(30),
  xWing(40),
  swordfish(80),
  xyWing(100),
  xyChain(150),
  coloring(180),
  aic(250);

  const SolvingTechnique(this.weight);
  final int weight;

  String get label => switch (this) {
        SolvingTechnique.nakedSingle => 'Naked Single',
        SolvingTechnique.hiddenSingle => 'Hidden Single',
        SolvingTechnique.nakedPair => 'Naked Pair',
        SolvingTechnique.hiddenPair => 'Hidden Pair',
        SolvingTechnique.pointingPair => 'Pointing Pair',
        SolvingTechnique.claimingPair => 'Claiming Pair',
        SolvingTechnique.nakedTriple => 'Naked Triple',
        SolvingTechnique.hiddenTriple => 'Hidden Triple',
        SolvingTechnique.xWing => 'X-Wing',
        SolvingTechnique.swordfish => 'Swordfish',
        SolvingTechnique.xyWing => 'XY-Wing',
        SolvingTechnique.xyChain => 'XY-Chain',
        SolvingTechnique.coloring => 'Coloring',
        SolvingTechnique.aic => 'AIC',
      };
}

/// One recorded application of a technique while analyzing/solving.
class TechniqueStep {
  final SolvingTechnique technique;
  final int? row;
  final int? col;
  final int? value;
  final String description;

  const TechniqueStep({
    required this.technique,
    this.row,
    this.col,
    this.value,
    this.description = '',
  });
}
