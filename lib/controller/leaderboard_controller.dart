import 'package:do_math/model/user_model.dart';
import 'package:do_math/model/user_service.dart';
import 'package:flutter/foundation.dart';
import 'streak_controller.dart';

class LeaderboardEntry {
  final int rank;
  final UserModel user;
  final int weeklyPoints;
  final int totalPoints;
  final int displayStreak;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.user,
    required this.weeklyPoints,
    required this.totalPoints,
    required this.displayStreak,
    required this.isCurrentUser,
  });
}

class LeaderboardController extends ChangeNotifier {
  final UserService _userService;
  final StreakController _streakController;

  LeaderboardController({
    required UserService userService,
    required StreakController streakController,
  })  : _userService = userService,
        _streakController = streakController;

  bool isLoading = false;
  String? errorMessage;

  // null = Overall, otherwise 'algebra', 'geometry', or 'probability'
  String? selectedTopic;
  List<LeaderboardEntry> entries = [];

  LeaderboardEntry? get currentUserEntry {
    for (final entry in entries) {
      if (entry.isCurrentUser) return entry;
    }
    return null;
  }

  Future<void> loadLeaderboard({
    required String? currentUserId,
    String? topic,
  }) async {
    selectedTopic = topic;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final users = await _userService.getLeaderboard(
        topic: topic,
        weekly: true,
        n: 20,
      );

      entries = List.generate(users.length, (index) {
        final user = users[index];
        final int weeklyPts = topic == null
            ? user.weeklyScore
            : (user.weeklyCategoricalScores[topic] ?? 0);
        final int totalPts = topic == null
            ? user.totalScore
            : (user.categoryScores[topic] ?? 0);

        return LeaderboardEntry(
          rank: index + 1,
          user: user,
          weeklyPoints: weeklyPts,
          totalPoints: totalPts,
          displayStreak: _streakController.displayStreak(
            currentStreak: user.currentStreak,
            lastPlayedDate: user.lastPlayedDate,
          ),
          isCurrentUser: user.userID == currentUserId,
        );
      });
    } catch (e) {
      errorMessage = 'Failed to load leaderboards: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}