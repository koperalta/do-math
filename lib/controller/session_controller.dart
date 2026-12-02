import 'dart:math';

import 'package:do_math/controller/daily_challenge_controller.dart';
import 'package:do_math/controller/elo_controller.dart';
import 'package:do_math/controller/streak_controller.dart';
import 'package:do_math/model/question_model.dart';
import 'package:do_math/model/question_service.dart';
import 'package:do_math/model/session_models.dart';
import 'package:do_math/model/user_model.dart';
import 'package:do_math/model/user_service.dart';
import 'package:flutter/foundation.dart';

class SessionController extends ChangeNotifier{
  final EloController _eloController;
  final StreakController _streakController;
  final QuestionService _questionService;
  final UserService _userService;

  SessionController(
    this._eloController,
    this._streakController,
    this._questionService,
    this._userService,
  );

  //session state
  bool isLoading = true;
  bool isSessionComplete = false;
  String? errorMessage;

  static const String dailyChallengeType = 'daily_challenge';

  bool get isDailyChallenge => _topic == dailyChallengeType;

  late UserModel _user;
  String _topic = '';
  List<QuestionModel> _questions = [];
  int _currentQuestion = 0;

  int _elo = 0;
  int _runningElo =0;
  int _runningScore = 0;
  int _correctCount = 0;
  double _totalTime = 0.0;

  SessionResultModel? sessionResult;
  
  final Stopwatch _questionStopwatch = Stopwatch();

  QuestionModel? get currentQuestion {
    if (_questions.isNotEmpty && _currentQuestion < _questions.length) {
      return _questions[_currentQuestion];
    }
    else {
      return null;
    }
  }

  int get currentQuestionNumber => _currentQuestion + 1;
  int get totalQuestions => _questions.length;
  int get runningElo => _runningElo;
  int get runningScore => _runningScore;
  double get runningAverageTime =>
      _currentQuestion == 0 ? 0.0 : _totalTime / _currentQuestion;

  Future<void> startSession(String sessionType, UserModel user) async {
    isLoading = true;
    isSessionComplete = false;
    errorMessage = null;
    sessionResult = null;

    notifyListeners();
    try {
      _user = user;
      _topic = sessionType;
      _elo = user.topicElo[sessionType] ?? 0;
      _runningElo = _elo;
      _runningScore = 0;
      _correctCount = 0;
      _totalTime = 0.0;
      _currentQuestion = 0;

      if (isDailyChallenge) {
        _elo = 0;
        _runningElo = 0;
        _questions = await _questionService.fetchDailyChallengeQuestions();
      } else {
        _elo = user.topicElo[sessionType] ?? 0;
        _runningElo = _elo;

        final QuestionDistribution distribution =
            _eloController.getDistribution(_runningElo);

        _questions = await _questionService.fetchQuestionsForSession(
          topic: _topic,
          distribution: distribution,
        );
      }

      if (_questions.isEmpty) {
        throw Exception('No questions found for $_topic.');
      }

      _questionStopwatch.reset();
      _questionStopwatch.start();
    } 
    catch (e) {
      errorMessage = e.toString();
    }
    finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitAnswer(int choiceIndex) async {
    final question = currentQuestion;
    if (question == null || isSessionComplete) {
      return false;
    }

    //update time
    _questionStopwatch.stop();
    final double answerTime = _questionStopwatch.elapsedMilliseconds / 1000.0;
    _totalTime += answerTime;

    //evaluate and update choice
    final bool isCorrect = choiceIndex == question.correctChoiceIndex;

    if (isCorrect) {
      _correctCount++;
      _runningScore += _calculateQuestionPoints(question.difficulty, answerTime);
    }

    if (!isDailyChallenge) {
      _runningElo = _eloController.updateElo(
        currentElo: _runningElo,
        difficulty: question.difficulty,
        answerTime: answerTime,
        isCorrect: isCorrect,
      );
    }

    if (_currentQuestion + 1 < _questions.length) {
      _currentQuestion++;
      _questionStopwatch.reset();
      _questionStopwatch.start();
      notifyListeners();
    } 
    else {
      await _finishSession();
    }

    return isCorrect;
  }

  Future<void> _finishSession() async {
    final double avgTime =
        _questions.isEmpty ? 0.0 : _totalTime / _questions.length;

    sessionResult = SessionResultModel(
      topic: _topic,
      totalQuestions: _questions.length,
      correctCount: _correctCount,
      sessionScore: _runningScore,
      startingElo: _elo,
      endingElo: _runningElo,
      averageTimeSeconds: double.parse(avgTime.toStringAsFixed(2)),
    );

    final int updateStreak = _streakController.calculateStreak(
      currentStreak: _user.currentStreak, lastPlayedDate: _user.lastPlayedDate
      );
    
    final double sessionAccuracy = _questions.isEmpty ? 0.0 : (_correctCount / _questions.length) * 100.0;

    final double previousAccuracy = _user.runningAccuracy[_topic] ?? 0.0;
    final double updatedAccuracy = previousAccuracy == 0.0 ? sessionAccuracy : (previousAccuracy * 0.8) + (sessionAccuracy * 0.2);

    if (isDailyChallenge) {
      final String todayUtc =
          DailyChallengeController.formatUtcDateKey(DateTime.now().toUtc());

      await _userService.updateUserAfterDailyChallenge(
        userID: _user.userID,
        addedScore: _runningScore,
        newStreak: updateStreak,
        utcDateKey: todayUtc,
      );
    } else {
      final int previousPeakElo = _user.peakElo[_topic] ?? 0;
      final double previousMastery = _user.topicMastery[_topic] ?? 0.0;

      int updatedPeakElo = previousPeakElo;
      double updatedMastery = previousMastery;

      if (_runningElo > previousPeakElo) {
        updatedPeakElo = _runningElo;
        final double eloProgress = (updatedPeakElo / 900.0).clamp(0.0, 1.0) * 100.0;
        final double calculatedMastery = (eloProgress * 0.80) + (updatedAccuracy * 0.20);
        updatedMastery = max(previousMastery, calculatedMastery).clamp(0.0, 100.0);
      }

      await _userService.updateUserAfterSession(
        userID: _user.userID,
        topic: _topic,
        addedScore: _runningScore,
        newElo: _runningElo,
        newStreak: updateStreak,
        newPeakElo: updatedPeakElo,
        newRunningAccuracy: double.parse(updatedAccuracy.toStringAsFixed(1)),
        newTopicMastery: double.parse(updatedMastery.toStringAsFixed(1)),
      );
    }

    isSessionComplete = true;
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