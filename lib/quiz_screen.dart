// quiz_screen.dart - The brain and face of the app (StatefulWidget)

import 'package:flutter/material.dart';
import 'question.dart';
import 'api_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // --- State variables ---
  List<Question> _questions = [];       // all fetched questions
  int _currentQuestionIndex = 0;        // which question we're on (0-9)
  int _score = 0;                       // correct answers so far
  bool _answered = false;               // did the user already tap an answer?
  bool _isLoading = true;               // are we still waiting for the API?
  String? _errorMessage;                // holds any error text

  @override
  void initState() {
    super.initState();
    _loadQuestions(); // fetch data as soon as the screen opens
  }

  Future<void> _loadQuestions() async {
    try {
      final questions = await ApiService.fetchQuestions();
      setState(() {
        _questions = questions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Called when the user taps an answer button
  void _handleAnswer(String selectedOption) {
    if (_answered) return; // ignore taps after the first one

    final isCorrect =
        selectedOption == _questions[_currentQuestionIndex].correctAnswer;

    setState(() {
      _answered = true;
      if (isCorrect) _score++;
    });
  }

  // Move to the next question (or show results if we're done)
  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _answered = false;
      });
    } else {
      // Quiz is finished — show a simple results dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Quiz Complete!'),
          content: Text('Your score: $_score / ${_questions.length}'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Reset everything and fetch fresh questions
                setState(() {
                  _isLoading = true;
                  _currentQuestionIndex = 0;
                  _score = 0;
                  _answered = false;
                  _questions = [];
                });
                _loadQuestions();
              },
              child: const Text('Play Again'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use the system theme so dark mode works automatically
    final colorScheme = Theme.of(context).colorScheme;

    // --- Loading state ---
    if (_isLoading) {
      return Scaffold(
        backgroundColor: colorScheme.surface,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // --- Error state ---
    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: colorScheme.surface,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 48),
                const SizedBox(height: 12),
                Text(
                  'Could not load questions.\nCheck your internet connection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.onSurface),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoading = true;
                      _errorMessage = null;
                    });
                    _loadQuestions();
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // --- Quiz state ---
    final currentQuestion = _questions[_currentQuestionIndex];

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Trivia Quiz'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Score: $_score',
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress indicator
            Text(
              'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (_currentQuestionIndex + 1) / _questions.length,
              backgroundColor: colorScheme.onSurface.withValues(alpha: 0.1),
              color: colorScheme.primary,
            ),
            const SizedBox(height: 28),

            // Question card
            Card(
              color: colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  currentQuestion.questionText,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Answer buttons (one per option)
            ...currentQuestion.options.map((option) {
              // Decide button color after the user has answered
              Color? buttonColor;
              if (_answered) {
                if (option == currentQuestion.correctAnswer) {
                  buttonColor = Colors.green.shade400;
                } else {
                  buttonColor = Colors.red.shade300;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor ?? colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  // Disable all buttons after the first tap
                  onPressed: _answered ? null : () => _handleAnswer(option),
                  child: Text(
                    option,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              );
            }),

            const Spacer(),

            // Next button only appears after an answer is chosen
            if (_answered)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _nextQuestion,
                child: Text(
                  _currentQuestionIndex < _questions.length - 1
                      ? 'Next Question'
                      : 'See Results',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
