class TopicMasteryRow {
  final String topicKey;
  final String displayName;
  final int currentElo;
  final double runningAccuracy;
  final double masteryPercent;

  const TopicMasteryRow({
    required this.topicKey,
    required this.displayName,
    required this.currentElo,
    required this.runningAccuracy,
    required this.masteryPercent,
  });
}