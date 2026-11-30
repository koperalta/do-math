enum QuestionDifficulty {easy, medium, hard}

class QuestionModel {
  final int questionID;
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
}