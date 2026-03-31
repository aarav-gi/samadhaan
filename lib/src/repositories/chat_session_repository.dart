import '../models.dart';
import '../services/local_storage.dart';

/// Thin repository wrapper so presentation code does not need to know
/// about SharedPreferences keys or storage details.
class ChatSessionRepository {
  ChatSessionRepository({LocalStorage? storage}) : _storage = storage ?? LocalStorage();

  final LocalStorage _storage;

  Future<List<ChatSession>> listSessions() => _storage.getChatSessions();

  Future<void> saveSession(ChatSession session) => _storage.saveChatSession(session);

  Future<void> deleteSession(String id) => _storage.deleteChatSession(id);

  Future<String?> getActiveSessionId() => _storage.getActiveChatSessionId();

  Future<void> setActiveSessionId(String? sessionId) =>
      _storage.setActiveChatSessionId(sessionId);

  Future<String> getPendingDraft() => _storage.getPendingChatDraft();

  Future<void> savePendingDraft(String value) => _storage.setPendingChatDraft(value);

  Future<void> clearPendingDraft() => _storage.clearPendingChatDraft();
}
