import 'package:do_math/controller/streak_controller.dart';
import 'package:do_math/model/daily_challenge_model.dart';
import 'package:do_math/model/question_model.dart';
import 'package:do_math/model/question_service.dart';
import 'package:do_math/model/user_model.dart';
import 'package:do_math/model/user_service.dart';
import 'package:flutter/foundation.dart';

class DailyChallengeController extends ChangeNotifier {
  final StreakController _streakController;
  final QuestionService _questionService;
  final UserService _userService;

  static const int completionBonus = 250;
  static const int easyCount = 4;
  static const int mediumCount = 4;
  static const int hardCount = 2;

  DailyChallengeController(
    this._streakController,
    this._questionService,
    this._userService,
  );

  bool isLoading = false;
  bool isComplete = false;
  String? errorMessage;

  late UserModel _user;
  String _activeDateKey = '';
  List<QuestionModel> _questions = [];
  int _currentQuestion = 0;

  int _runningScore = 0;
  int _correctCount = 0;
  double _totalTime = 0.0;

  DailyChallengeResult? result;

  final Stopwatch _questionStopwatch = Stopwatch();

  QuestionModel? get currentQuestion {
    if (_questions.isNotEmpty && _currentQuestion < _questions.length) {
      return _questions[_currentQuestion];
    }
    return null;
  }

  int get currentQuestionNumber => _currentQuestion + 1;
  int get totalQuestions => _questions.length;
  int get runningScore => _runningScore;
  int get correctCount => _correctCount;
  double get runningAverageTime =>
      _currentQuestion == 0 ? 0.0 : _totalTime / _currentQuestion;

  String get todayDateKey => formatUtcDateKey(DateTime.now().toUtc());

  bool hasCompletedToday(UserModel user) {
    return user.lastDailyChallengeDate == todayDateKey;
  }

  static String formatUtcDateKey(DateTime date) {
    final utc = date.toUtc();
    final year = utc.year.toString().padLeft(4, '0');
    final month = utc.month.toString().padLeft(2, '0');
    final day = utc.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> startChallenge(UserModel user) async {
    isLoading = true;
    isComplete = false;
    errorMessage = null;
    result = null;
    notifyListeners();

    try {
      final nowUtc = DateTime.now().toUtc();
      _activeDateKey = formatUtcDateKey(nowUtc);

      if (user.lastDailyChallengeDate == _activeDateKey) {
        errorMessage = "You have already completed today's Daily Challenge.";
        return;
      }

      _user = user;
      _runningScore = 0;
      _correctCount = 0;
      _totalTime = 0.0;
      _currentQuestion = 0;

      _questions = await _questionService.fetchDailyChallengeQuestions(
        utcDate: nowUtc,
        easyCount: easyCount,
        mediumCount: mediumCount,
        hardCount: hardCount,
      );

      if (_questions.isEmpty) {
        throw Exception('No questions available for the Daily Challenge.');
      }

      _questionStopwatch.reset();
      _questionStopwatch.start();
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitAnswer(int choiceIndex) async {
    final question = currentQuestion;
    if (question == null || isComplete) {
      return false;
    }

    _questionStopwatch.stop();
    final double answerTime = _questionStopwatch.elapsedMilliseconds / 1000.0;
    _totalTime += answerTime;

    final bool isCorrect = choiceIndex == question.correctChoiceIndex;

    if (isCorrect) {
      _correctCount++;
      _runningScore += _calculateQuestionPoints(question.difficulty, answerTime);
    }

    if (_currentQuestion + 1 < _questions.length) {
      _currentQuestion++;
      _questionStopwatch.reset();
      _questionStopwatch.start();
      notifyListeners();
    } else {
      await _finishChallenge();
    }

    return isCorrect;
  }

  Future<void> _finishChallenge() async {
    final double avgTime =
        _questions.isEmpty ? 0.0 : _totalTime / _questions.length;
    final int finalTotalScore = _runningScore + completionBonus;

    final int updatedStreak = _streakController.calculateStreak(
      currentStreak: _user.currentStreak,
      lastPlayedDate: _user.lastPlayedDate,
    );

    try {
      await _userService.updateUserAfterDailyChallenge(
        userID: _user.userID,
        addedScore: finalTotalScore,
        newStreak: updatedStreak,
        dailyChallengeDateKey: _activeDateKey,
      );

      result = DailyChallengeResult(
        dateKey: _activeDateKey,
        totalQuestions: _questions.length,
        correctCount: _correctCount,
        baseScore: _runningScore,
        completionBonus: completionBonus,
        totalScore: finalTotalScore,
        averageTimeSeconds: double.parse(avgTime.toStringAsFixed(2)),
      );
      isComplete = true;
    } catch (e) {
      errorMessage = 'Failed to save Daily Challenge results: $e';
    } finally {
      notifyListeners();
    }
  }

  void reset() {
    _questionStopwatch.stop();
    _questionStopwatch.reset();
    _questions = [];
    _currentQuestion = 0;
    _runningScore = 0;
    _correctCount = 0;
    _totalTime = 0.0;
    _activeDateKey = '';
    isLoading = false;
    isComplete = false;
    errorMessage = null;
    result = null;
    notifyListeners();
  }

  int _calculateQuestionPoints(QuestionDifficulty difficulty, double seconds) {
    int points;
    switch (difficulty) {
      case QuestionDifficulty.easy:
        points = 100;
        break;
      case QuestionDifficulty.medium:
        points = 150;
        break;
      case QuestionDifficulty.hard:
        points = 200;
        break;
    }

    final int timeBonus = seconds < 10 ? ((10 - seconds) * 5).round() : 0;
    return points + timeBonus;
  }
}