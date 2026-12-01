import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:do_math/model/question_model.dart';
import 'package:do_math/model/session_models.dart';

class QuestionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<QuestionModel>> fetchQuestionsForSession({
    required String topic,
    required QuestionDistribution distribution,
  }) async {
    final results = await Future.wait([
      _fetchByDifficulty(topic, 'easy', distribution.easyCount),
      _fetchByDifficulty(topic, 'medium', distribution.mediumCount),
      _fetchByDifficulty(topic, 'hard', distribution.hardCount),
    ]);

    return [
      ...results[0],
      ...results[1],
      ...results[2],
    ];
  }

  Future<List<QuestionModel>> fetchDailyChallengeQuestions({
    required DateTime utcDate,
    int easyCount = 4,
    int mediumCount = 4,
    int hardCount = 2,
  }) async {
    final utc = utcDate.toUtc();
    final int baseSeed = utc.year * 10000 + utc.month * 100 + utc.day;

    final results = await Future.wait([
      _fetchSeededByDifficulty('easy', easyCount, baseSeed * 10 + 1),
      _fetchSeededByDifficulty('medium', mediumCount, baseSeed * 10 + 2),
      _fetchSeededByDifficulty('hard', hardCount, baseSeed * 10 + 3),
    ]);

    return [
      ...results[0],
      ...results[1],
      ...results[2],
    ];
  }

  Future<List<QuestionModel>> _fetchByDifficulty(
    String topic,
    String difficulty,
    int count,
  ) async {
    if (count <= 0) return [];

    final snapshot = await _db
        .collection('questions')
        .where('topic', isEqualTo: topic)
        .where('difficulty', isEqualTo: difficulty)
        .get();

    final questions = snapshot.docs
        .map((doc) => QuestionModel.fromFirestore(doc))
        .toList();

    questions.shuffle();
    return questions.take(count).toList();
  }

  Future<List<QuestionModel>> _fetchSeededByDifficulty(
    String difficulty,
    int count,
    int seed,
  ) async {
    if (count <= 0) return [];

    final snapshot = await _db
        .collection('questions')
        .where('difficulty', isEqualTo: difficulty)
        .get();

    final questions = snapshot.docs
        .map((doc) => QuestionModel.fromFirestore(doc))
        .toList()
      ..sort((a, b) => a.questionID.compareTo(b.questionID));

    questions.shuffle(Random(seed));
    return questions.take(count).toList();
  }
}