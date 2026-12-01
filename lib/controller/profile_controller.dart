import 'package:do_math/controller/streak_controller.dart';
import 'package:do_math/model/profile_models.dart';
import 'package:do_math/model/user_model.dart';
import 'package:do_math/model/user_service.dart';
import 'package:flutter/foundation.dart';

class ProfileController extends ChangeNotifier {
  final UserService _userService;
  final StreakController _streakController;

  static const Map<String, String> _topicLabels = {
    'algebra': 'Algebra',
    'geometry': 'Geometry',
    'probability': 'Probability',
  };

  ProfileController(
    this._userService,
    this._streakController, 
  );

  bool isLoading = false;
  String? errorMessage;
  UserModel? user;

  int get displayStreak {
    if (user == null) return 0;
    return _streakController.displayStreak(
      currentStreak: user!.currentStreak,
      lastPlayedDate: user!.lastPlayedDate,
    );
  }

  List<TopicMasteryRow> get masteryTable {
    if (user == null) return [];

    return _topicLabels.entries.map((entry) {
      final key = entry.key;
      return TopicMasteryRow(
        topicKey: key,
        displayName: entry.value,
        currentElo: user!.topicElo[key] ?? 0,
        runningAccuracy: user!.runningAccuracy[key] ?? 0.0,
        masteryPercent: user!.topicMastery[key] ?? 0.0,
      );
    }).toList();
  }

  Future<void> loadProfile(String userID) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      user = await _userService.getUser(userID);
      if (user == null) {
        errorMessage = 'User profile not found.';
      }
    } catch (e) {
      errorMessage = 'Failed to load profile: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}