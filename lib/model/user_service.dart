import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:do_math/model/user_model.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.userID).set(user.toFirestore());
  }

  Future<UserModel?> getUser(String userID) async {
    final doc = await _db.collection('users').doc(userID).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<void> updateUserAfterSession({
    required String userID,
    required String topic,
    required int addedScore,
    required int newElo,
    required int newStreak,
    required int newPeakElo,
    required double newRunningAccuracy,
    required double newTopicMastery,
  }) async {
    await _db.collection('users').doc(userID).update({
      'overallScore': FieldValue.increment(addedScore),
      'weeklyOverallScore': FieldValue.increment(addedScore),
      'categoryScores.$topic': FieldValue.increment(addedScore),
      'weeklyCategoryScores.$topic': FieldValue.increment(addedScore),
      'elo.$topic': newElo,
      'peakElo.$topic': newPeakElo,
      'runningAccuracy.$topic': newRunningAccuracy,
      'topicMastery.$topic': newTopicMastery,
      'currentStreak': newStreak,
      'lastPlayedDate': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateUserAfterDailyChallenge({
    required String userID,
    required int addedScore,
    required int newStreak,
    required String dailyChallengeDateKey,
  }) async {
    await _db.collection('users').doc(userID).update({
      'overallScore': FieldValue.increment(addedScore),
      'weeklyOverallScore': FieldValue.increment(addedScore),
      'currentStreak': newStreak,
      'lastPlayedDate': FieldValue.serverTimestamp(),
      'lastDailyChallengeDate': dailyChallengeDateKey,
    });
  }

  Future<List<UserModel>> getLeaderboard({
    String? topic,
    required bool weekly,
    int n = 20,
  }) async {
    final String fetchCat;
    if (topic == null) {
      fetchCat = weekly ? 'weeklyOverallScore' : 'overallScore';
    } else {
      fetchCat = weekly
          ? 'weeklyCategoryScores.$topic'
          : 'categoryScores.$topic';
    }

    final list = await _db
        .collection('users')
        .orderBy(fetchCat, descending: true)
        .limit(n)
        .get();

    return list.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
  }
}