import 'package:flutter_test/flutter_test.dart';
import 'package:samadhaan_app/src/models.dart';

void main() {
  test('ChatMessage serializes and restores status safely', () {
    final message = ChatMessage.user(
      'Explain photosynthesis',
      subject: 'Biology',
      answerStyle: 'Step-by-step',
    );

    final decoded = ChatMessage.fromJson(message.toJson());

    expect(decoded.text, 'Explain photosynthesis');
    expect(decoded.isMe, isTrue);
    expect(decoded.subject, 'Biology');
    expect(decoded.answerStyle, 'Step-by-step');
    expect(decoded.status, ChatMessageStatus.sent);
  });

  test('ChatSession restores nested messages', () {
    final session = ChatSession(
      id: 'chat_1',
      title: 'Newton laws',
      lastUpdated: DateTime.parse('2026-03-30T10:00:00.000Z'),
      messages: [
        ChatMessage.user('Explain Newton law'),
        ChatMessage.ai('Newton laws describe motion.'),
      ],
    );

    final decoded = ChatSession.fromJson(session.toJson());

    expect(decoded.id, 'chat_1');
    expect(decoded.messages, hasLength(2));
    expect(decoded.messages.last.isMe, isFalse);
  });
}
