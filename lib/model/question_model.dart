import 'package:cloud_firestore/cloud_firestore.dart';

enum QuestionDifficulty {easy, medium, hard}

class QuestionModel {
  final String questionID;
  final String topic;
  final String subtopic;
  final QuestionDifficulty difficulty;
  final String question;
  final List<String> choices;
  final int correctChoiceIndex;

  const QuestionModel({
    required this.questionID, 
    required this.topic, 
    required this.subtopic, 
    required this.difficulty, 
    required this.question, 
    required this.choices, 
    required this.correctChoiceIndex,
  });

  factory QuestionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuestionModel(
      questionID: doc.id,
      topic: data['topic'] ?? '',
      subtopic: data['subtopic'] ?? '',
      difficulty: _parseDifficulty(data['difficulty']),
      question: data['question'] ?? '',
      choices: List<String>.from(data['choices'] ?? []),
      correctChoiceIndex: data['correctChoiceIndex'] ?? 0,
    );
  }

  static QuestionDifficulty _parseDifficulty(String? value) {
    switch (value?.toLowerCase()) {
      case 'medium':
        return QuestionDifficulty.medium;
      case 'hard':
        return QuestionDifficulty.hard;
      default:
        return QuestionDifficulty.easy;
    }
  }
}
