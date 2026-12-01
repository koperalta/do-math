import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userID;
  final String username;
  final int totalScore;
  final Map<String, int> categoryScores;
  final int weeklyScore;
  final Map<String, int> weeklyCategoricalScores;
  final Map<String, int> topicElo;
  final int currentStreak;
  final Map<String, int> peakElo;
  final Map<String, double> runningAccuracy;
  final Map<String, double> topicMastery;
  final DateTime? lastPlayedDate;
  final String? lastDailyChallengeDate;

  const UserModel({
    required this.userID, 
    required this.username, 
    required this.totalScore, 
    required this.categoryScores, 
    required this.weeklyScore, 
    required this.weeklyCategoricalScores, 
    required this.topicElo, 
    required this.currentStreak,
    required this.peakElo,
    required this.runningAccuracy,
    required this.topicMastery,
    this.lastPlayedDate,
    this.lastDailyChallengeDate,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel(
      userID: doc.id,
      username: data['username'] ?? 'Player',
      totalScore: data['overallScore'] ?? 0,
      categoryScores: Map<String, int>.from(
        data['categoryScores'] ?? {'algebra': 0, 'geometry': 0, 'probability': 0},
      ),
      weeklyScore: data['weeklyOverallScore'] ?? 0,
      weeklyCategoricalScores: Map<String, int>.from(
        data['weeklyCategoryScores'] ?? {'algebra': 0, 'geometry': 0, 'probability': 0},
      ),
      topicElo: Map<String, int>.from(
        data['elo'] ?? {'algebra': 0, 'geometry': 0, 'probability': 0},
      ),
      peakElo: Map<String, int>.from(
        data['peakElo'] ?? {'algebra': 0, 'geometry': 0, 'probability': 0},
      ),
      runningAccuracy: _parseDoubleMap(data['runningAccuracy']),
      topicMastery: _parseDoubleMap(data['topicMastery']),
      currentStreak: data['currentStreak'] ?? 0,
      lastPlayedDate: (data['lastPlayedDate'] as Timestamp?)?.toDate(),
      lastDailyChallengeDate: data['lastDailyChallengeDate'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      'overallScore': totalScore,
      'categoryScores': categoryScores,
      'weeklyOverallScore': weeklyScore,
      'weeklyCategoryScores': weeklyCategoricalScores,
      'elo': topicElo,
      'peakElo': peakElo,
      'runningAccuracy': runningAccuracy,
      'topicMastery': topicMastery,
      'currentStreak': currentStreak,
      'lastPlayedDate': lastPlayedDate != null
          ? Timestamp.fromDate(lastPlayedDate!)
          : null,
      'lastDailyChallengeDate': lastDailyChallengeDate,
    };
  }

  static Map<String, double> _parseDoubleMap(dynamic raw) {
    if (raw is! Map) {
      return {'algebra': 0.0, 'geometry': 0.0, 'probability': 0.0};
    }
    return raw.map(
      (key, value) => MapEntry(key.toString(), (value as num).toDouble()),
    );
  }
}