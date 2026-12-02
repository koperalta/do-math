import 'dart:math';

import 'package:do_math/model/question_model.dart';
import 'package:do_math/model/session_models.dart';

class EloController {

  //Factor to manage how fast elo moves
  static const double eloFactor = 30.0;

  static const Map<QuestionDifficulty, int> _questionRatings = {
    QuestionDifficulty.easy: 100,
    QuestionDifficulty.medium: 300,
    QuestionDifficulty.hard: 700,
  };

  static const Map<QuestionDifficulty, double> _targetTime = {
    QuestionDifficulty.easy: 20.0,
    QuestionDifficulty.medium: 30.0,
    QuestionDifficulty.hard: 40.0,
  };

  int getTier(int currentElo) {
    if (currentElo < 150) return 1;
    if (currentElo < 300) return 2;
    if (currentElo < 450) return 3;
    if (currentElo < 600) return 4;
    if (currentElo < 750) return 5;
    if (currentElo < 900) return 6;
    return 7;
  }

  QuestionDistribution getDistribution(int currentElo) {
    switch (getTier(currentElo)) {
      case 1:
        return const QuestionDistribution(
          easyCount: 10, mediumCount: 0, hardCount: 0
        );
      case 2:
        return const QuestionDistribution(
          easyCount: 7, mediumCount: 3, hardCount: 0
        );
      case 3:
        return const QuestionDistribution(
          easyCount: 4, mediumCount: 5, hardCount: 1
        );
      case 4:
        return const QuestionDistribution(
          easyCount: 2, mediumCount: 6, hardCount: 2
        );
      case 5:
        return const QuestionDistribution(
          easyCount: 1, mediumCount: 5, hardCount: 4
        );
      case 6:
        return const QuestionDistribution(
          easyCount: 0, mediumCount: 3, hardCount: 7
        );
      case 7:
      default:
        return const QuestionDistribution(
          easyCount: 0, mediumCount: 0, hardCount: 10
        );
    }
  }

  int updateElo({
    required int currentElo, 
    required QuestionDifficulty difficulty,
    required double answerTime,
    required bool isCorrect,
    }) {
    int questionRating = _questionRatings[difficulty]!;
    double expectedScore = 1.0 / (1.0 + pow(10, (questionRating - currentElo) / 400.0));
    double score = isCorrect ? 1.0 : 0.0;
    double eloAdd = eloFactor * (score - expectedScore);

    //add bonus for speed
    if (isCorrect) {
      double targetTime = _targetTime[difficulty]!;
      if (answerTime < targetTime) {
        double speedRatio = (targetTime - answerTime) / targetTime;
        eloAdd *= (1.0 + (0.5*speedRatio));
      }
      if (eloAdd < 2.0) {
        eloAdd = 2.0;
      }
    }
    

    int updatedElo = currentElo + eloAdd.round();
    //set lower and upper elo bound
    return updatedElo.clamp(0, 3000);
  }
}