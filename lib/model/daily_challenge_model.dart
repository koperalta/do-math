class DailyChallengeResult {
  final String dateKey;
  final int totalQuestions;
  final int correctCount;
  final int baseScore;
  final int completionBonus;
  final int totalScore;
  final double averageTimeSeconds;

  const DailyChallengeResult({
    required this.dateKey,
    required this.totalQuestions,
    required this.correctCount,
    required this.baseScore,
    required this.completionBonus,
    required this.totalScore,
    required this.averageTimeSeconds,
  });

  double get accuracyPercent =>
      totalQuestions == 0 ? 0.0 : (correctCount / totalQuestions) * 100.0;
}