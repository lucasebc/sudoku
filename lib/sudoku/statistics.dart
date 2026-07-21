import 'solving_technique.dart';

/// Aggregated stats from analyzing or solving a puzzle.
class PuzzleStatistics {
  final Map<SolvingTechnique, int> techniqueCounts;
  final int techniqueScore;
  final int clueScore;
  final int complexityScore;
  final int finalScore;
  final int clueCount;
  final int logicalDepth;
  final bool requiredSearch;

  const PuzzleStatistics({
    required this.techniqueCounts,
    required this.techniqueScore,
    required this.clueScore,
    required this.complexityScore,
    required this.finalScore,
    required this.clueCount,
    required this.logicalDepth,
    required this.requiredSearch,
  });

  factory PuzzleStatistics.empty() => const PuzzleStatistics(
        techniqueCounts: {},
        techniqueScore: 0,
        clueScore: 0,
        complexityScore: 0,
        finalScore: 0,
        clueCount: 0,
        logicalDepth: 0,
        requiredSearch: false,
      );

  int countFor(SolvingTechnique technique) =>
      techniqueCounts[technique] ?? 0;
}
