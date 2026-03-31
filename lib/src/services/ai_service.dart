import 'package:firebase_auth/firebase_auth.dart';

import '../config/api_config.dart';
import '../models.dart';
import 'network_service.dart';

class AiService {
  AiService._internal();
  static final AiService _instance = AiService._internal();
  factory AiService() => _instance;

  final NetworkService _network = NetworkService();

  Future<String> askQuestion({
    required String prompt,
    String subject = 'general',
    String className = '10',
    String answerStyle = 'Explain clearly',
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Please login to use AI Chat.');

    final token = await user.getIdToken(false);
    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please login again.');
    }

    final data = await _network.postJson(
      ApiConfig.aiChat,
      headers: {'Authorization': 'Bearer $token'},
      body: {
        'prompt': prompt.trim(),
        'subject': subject,
        'className': className,
        'answerStyle': answerStyle,
      },
    );

    if (data['success'] != true) {
      throw Exception((data['message'] ?? 'AI request failed').toString());
    }

    final answer = (data['answer'] ?? data['response'] ?? '').toString().trim();
    if (answer.isEmpty) {
      throw Exception('AI returned an empty response. Please try again.');
    }
    return answer;
  }

  static List<String> get suggestedQuestions => [
        "Explain Newton's laws of motion",
        'What is photosynthesis?',
        'Solve: x² + 5x + 6 = 0',
        'Explain the water cycle',
        'Difference between mitosis and meiosis?',
        'Explain the French Revolution',
        "What is Ohm's law?",
        'How do vaccines work?',
      ];

  ChatMessage buildAiMessage(String text) => ChatMessage.ai(text);
}
