class QuestionDistribution {
  final int easyCount;
  final int mediumCount;
  final int hardCount;

  const QuestionDistribution({
    required this.easyCount,
    required this.mediumCount,
    required this.hardCount,
  });
}

class SessionResultModel {
  final String topic;
  final int totalQuestions;
  final int correctCount;
  final int sessionScore;
  final int startingElo;
  final int endingElo;
  final double averageTimeSeconds;

  const SessionResultModel({
    required this.topic,
    required this.totalQuestions,
    required this.correctCount,
    required this.sessionScore,
    required this.startingElo,
    required this.endingElo,
    required this.averageTimeSeconds,
  });

  int get eloDelta => endingElo - startingElo;
}