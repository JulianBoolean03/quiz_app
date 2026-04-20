// api_service.dart - The "waiter" that fetches data from the API

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'question.dart';

class ApiService {
  // Sends a GET request to Open Trivia DB and returns a list of Question objects
  static Future<List<Question>> fetchQuestions() async {
    final url = Uri.parse(
      'https://opentdb.com/api.php?amount=10&category=9&difficulty=easy&type=multiple',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List results = data['results'];

        // Convert each JSON object into a Question using our factory constructor
        return results.map((item) => Question.fromJson(item)).toList();
      } else {
        throw Exception('Server returned status: ${response.statusCode}');
      }
    } catch (e) {
      // Wrapping in try-catch handles no internet, timeouts, etc.
      throw Exception('Failed to fetch questions: $e');
    }
  }
}
