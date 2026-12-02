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

  Future<List<QuestionModel>> fetchDailyChallengeQuestions() async {
    const topics = ['algebra', 'geometry', 'statistics'];

    final results = await Future.wait(
      topics.map((topic) => _fetchRandomEasyOrMedium(topic)),
    );

    return results.whereType<QuestionModel>().toList();
  }

  Future<QuestionModel?> _fetchRandomEasyOrMedium(String topic) async {
    final snapshot = await _db
        .collection('questions')
        .where('topic', isEqualTo: topic)
        .where('difficulty', whereIn: ['easy', 'medium'])
        .get();

    if (snapshot.docs.isEmpty) return null;

    final questions = snapshot.docs
        .map((doc) => QuestionModel.fromFirestore(doc))
        .toList();

    questions.shuffle();
    return questions.first;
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