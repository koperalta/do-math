class UserModel {
  final String userID;
  final String username;
  final int totalScore;
  final Map<String, int> categoryScores;
  final int weeklyScore;
  final Map<String, int> weeklyCategoricalScores;
  final Map<String, int> topicElo;
  final int currentStreak;
  final DateTime? lastPlayedDate;

  const UserModel({
    required this.userID, 
    required this.username, 
    required this.totalScore, 
    required this.categoryScores, 
    required this.weeklyScore, 
    required this.weeklyCategoricalScores, 
    required this.topicElo, 
    required this.currentStreak, 
    this.lastPlayedDate,
  });
}