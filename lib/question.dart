// question.dart - The data model (blueprint for one trivia question)

import 'package:html_unescape/html_unescape.dart';

final _unescape = HtmlUnescape();

class Question {
  final String questionText;
  final String correctAnswer;
  final List<String> options; // shuffled: correct + 3 wrong mixed together

  Question({
    required this.questionText,
    required this.correctAnswer,
    required this.options,
  });

  // Factory constructor: turns raw JSON into a Question object
  factory Question.fromJson(Map<String, dynamic> json) {
    // Start with the 3 wrong answers, then toss in the correct one
    List<String> allOptions = List<String>.from(json['incorrect_answers']);
    allOptions.add(json['correct_answer']);

    // Shuffle so the right answer isn't always the last button
    allOptions.shuffle();

    return Question(
      questionText: _unescape.convert(json['question']),
      correctAnswer: _unescape.convert(json['correct_answer']),
      options: allOptions.map(_unescape.convert).toList(),
    );
  }
}
