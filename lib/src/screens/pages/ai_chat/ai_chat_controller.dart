import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models.dart';
import '../../../services/ai_service.dart';
import '../../../services/connectivity_service.dart';
import '../../../services/local_storage.dart';
import '../../../widgets/common.dart';

class AiChatController extends ChangeNotifier {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final AiService _aiService = AiService();
  final LocalStorage _storage = LocalStorage();
  final ConnectivityService _connectivity = ConnectivityService();

  final List<ChatMessage> _messages = <ChatMessage>[];
  List<ChatSession> _chatSessions = <ChatSession>[];

  bool _bootstrapping = true;
  bool _sending = false;
  bool _showSuggestions = true;
  bool _showSubjectPicker = false;
  bool _wasRestored = false;
  bool _disposed = false;

  String _selectedSubject = 'General';
  String _answerStyle = 'Explain clearly';
  String _selectedClass = '10';
  String? _activeSessionId;
  String? _lastSentPrompt;
  String? _lastError;

  NetworkStatus _networkStatus = NetworkStatus.unknown;
  int _requestCounter = 0;
  int? _activeRequestId;
  final Set<int> _cancelledRequests = <int>{};

  StreamSubscription<NetworkStatus>? _connectivitySub;

  static const subjects = <String>[
    'General',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
    'English',
    'History',
    'Computer Science',
  ];

  static const answerStyles = <String>[
    'Explain clearly',
    'Step-by-step',
    'Short & simple',
    'With examples',
    'Exam-focused',
  ];

  static const classes = <String>['6', '7', '8', '9', '10', '11', '12'];

  List<ChatMessage> get messages => List<ChatMessage>.unmodifiable(_messages);
  List<ChatSession> get chatSessions => List<ChatSession>.unmodifiable(_chatSessions);
  bool get bootstrapping => _bootstrapping;
  bool get sending => _sending;
  bool get showSuggestions => _showSuggestions;
  bool get showSubjectPicker => _showSubjectPicker;
  bool get wasRestored => _wasRestored;
  String get selectedSubject => _selectedSubject;
  String get answerStyle => _answerStyle;
  String get selectedClass => _selectedClass;
  String? get activeSessionId => _activeSessionId;
  String? get lastSentPrompt => _lastSentPrompt;
  String? get lastError => _lastError;
  NetworkStatus get networkStatus => _networkStatus;

  void initialize() {
    textController.addListener(_persistDraft);
    _networkStatus = _connectivity.current;
    _connectivitySub = _connectivity.statusStream.listen((status) {
      _networkStatus = status;
      _notifySafely();
    });
    unawaited(_restoreState());
  }

  Future<void> _restoreState() async {
    final prefs = await _storage.getUserPreferences();
    final sessions = await _storage.getChatSessions();
    final draft = await _storage.getPendingChatDraft();
    final activeId = await _storage.getActiveChatSessionId();

    ChatSession? initialSession;
    if (activeId != null) {
      for (final session in sessions) {
        if (session.id == activeId) {
          initialSession = session;
          break;
        }
      }
    }
    initialSession ??= sessions.isNotEmpty ? sessions.first : null;

    _selectedClass = prefs.className;
    _chatSessions = sessions;
    _activeSessionId = initialSession?.id;
    _messages
      ..clear()
      ..addAll(initialSession?.messages ?? <ChatMessage>[_welcomeMessage()]);
    _showSuggestions = _messages.length <= 1;
    textController.text = draft;
    _wasRestored = initialSession != null;
    _bootstrapping = false;
    _lastSentPrompt =
        initialSession == null ? null : _latestUserPromptFrom(initialSession.messages);

    _notifySafely();
    _scrollToBottom(delay: 120);
  }

  ChatMessage _welcomeMessage() {
    return ChatMessage.ai(
      'Namaste! 👋 I\'m your AI Study Tutor.\n\nAsk me anything — science, math, history, or any subject. I\'m here to help you learn, revise, and stay confident.',
    );
  }

  Future<void> _persistDraft() async {
    await _storage.setPendingChatDraft(textController.text);
  }

  Future<void> _persistCurrentSession() async {
    if (_messages.isEmpty) return;

    final title = _buildSessionTitle(_messages);
    final sessionId =
        _activeSessionId ?? 'chat_${DateTime.now().microsecondsSinceEpoch}';
    final session = ChatSession(
      id: sessionId,
      title: title,
      lastUpdated: DateTime.now(),
      messages: List<ChatMessage>.from(_messages),
    );

    await _storage.saveChatSession(session);
    _chatSessions = await _storage.getChatSessions();
    _activeSessionId = sessionId;
    _notifySafely();
  }

  String _buildSessionTitle(List<ChatMessage> messages) {
    String source = 'New Chat';
    for (final message in messages) {
      if (message.isMe && message.text.trim().isNotEmpty) {
        source = message.text.trim();
        break;
      }
    }
    return source.length > 42 ? '${source.substring(0, 42)}…' : source;
  }

  String? _latestUserPromptFrom(List<ChatMessage> messages) {
    for (final message in messages.reversed) {
      if (message.isMe && message.text.trim().isNotEmpty) {
        return message.text;
      }
    }
    return null;
  }

  void toggleContextPicker() {
    _showSubjectPicker = !_showSubjectPicker;
    _notifySafely();
  }

  void setSubject(String value) {
    _selectedSubject = value;
    _notifySafely();
  }

  void setAnswerStyle(String value) {
    _answerStyle = value;
    _notifySafely();
  }

  void setClassName(String value) {
    _selectedClass = value;
    _notifySafely();
  }

  Future<void> send([String? override]) async {
    final text = (override ?? textController.text).trim();
    if (text.isEmpty || _sending) return;

    HapticFeedback.lightImpact();
    final online = await _connectivity.isOnline();
    if (!online) {
      _networkStatus = NetworkStatus.offline;
      _showSuggestions = false;
      _ensureActiveSession();
      _messages.add(ChatMessage.user(
        text,
        subject: _selectedSubject,
        answerStyle: _answerStyle,
      ));
      _messages.add(ChatMessage.ai(
        'You are offline right now. Reconnect and tap retry to generate an answer.',
        status: ChatMessageStatus.failed,
      ));
      _lastSentPrompt = text;
      _lastError = 'offline';
      textController.clear();
      _notifySafely();
      await _persistCurrentSession();
      await _storage.clearPendingChatDraft();
      _scrollToBottom(delay: 100);
      return;
    }

    final requestId = ++_requestCounter;
    _activeRequestId = requestId;
    final userMsg = ChatMessage.user(
      text,
      subject: _selectedSubject,
      answerStyle: _answerStyle,
    );

    _ensureActiveSession();
    _messages.add(userMsg);
    _sending = true;
    _showSuggestions = false;
    _lastSentPrompt = text;
    _lastError = null;
    textController.clear();
    _notifySafely();

    await _storage.clearPendingChatDraft();
    await _persistCurrentSession();
    _scrollToBottom();

    try {
      final answer = await _aiService.askQuestion(
        prompt: text,
        subject: _selectedSubject,
        className: _selectedClass,
        answerStyle: _answerStyle,
      );

      if (_cancelledRequests.contains(requestId) || _activeRequestId != requestId) {
        return;
      }

      _messages.add(ChatMessage.ai(answer));
      _sending = false;
      _activeRequestId = null;
      _notifySafely();
      await _storage.incrementStat('questionsAttempted');
      await _persistCurrentSession();
    } catch (error) {
      if (_cancelledRequests.contains(requestId) || _activeRequestId != requestId) {
        return;
      }

      _messages.add(ChatMessage.ai(
        _friendlyError(error.toString()),
        status: ChatMessageStatus.failed,
      ));
      _sending = false;
      _activeRequestId = null;
      _lastError = error.toString();
      _notifySafely();
      await _persistCurrentSession();
    }

    _scrollToBottom(delay: 100);
  }

  void _ensureActiveSession() {
    _activeSessionId ??= 'chat_${DateTime.now().microsecondsSinceEpoch}';
  }

  Future<void> cancelCurrentResponse() async {
    if (!_sending || _activeRequestId == null) return;

    HapticFeedback.selectionClick();
    _cancelledRequests.add(_activeRequestId!);
    _messages.add(ChatMessage.ai(
      'Generation stopped. You can retry or regenerate the answer.',
      status: ChatMessageStatus.cancelled,
    ));
    _sending = false;
    _activeRequestId = null;
    _notifySafely();
    await _persistCurrentSession();
    _scrollToBottom(delay: 80);
  }

  Future<void> retryLast() async {
    if (_lastSentPrompt == null || _lastSentPrompt!.trim().isEmpty) return;
    if (_messages.isNotEmpty && !_messages.last.isMe) {
      _messages.removeLast();
      _notifySafely();
    }
    await _persistCurrentSession();
    await send(_lastSentPrompt);
  }

  Future<void> regenerateLast() async {
    if (_lastSentPrompt == null || _lastSentPrompt!.trim().isEmpty || _sending) {
      return;
    }

    HapticFeedback.mediumImpact();
    if (_messages.isNotEmpty && !_messages.last.isMe) {
      _messages.removeLast();
      _notifySafely();
    }
    await _persistCurrentSession();
    await send(_lastSentPrompt);
  }

  Future<void> clearChat() async {
    if (_messages.isNotEmpty) {
      await _persistCurrentSession();
    }

    _messages
      ..clear()
      ..add(_welcomeMessage());
    _activeSessionId = null;
    _sending = false;
    _showSuggestions = true;
    _lastSentPrompt = null;
    _lastError = null;
    _wasRestored = false;
    await _storage.setActiveChatSessionId(null);
    _notifySafely();
    _scrollToBottom(delay: 80);
  }

  Future<void> restoreSession(ChatSession session) async {
    HapticFeedback.selectionClick();
    await _storage.setActiveChatSessionId(session.id);
    _activeSessionId = session.id;
    _messages
      ..clear()
      ..addAll(session.messages.isNotEmpty
          ? session.messages
          : <ChatMessage>[_welcomeMessage()]);
    _showSuggestions = _messages.length <= 1;
    _sending = false;
    _lastSentPrompt = _latestUserPromptFrom(session.messages);
    _wasRestored = true;
    _notifySafely();
    _scrollToBottom(delay: 120);
  }

  Future<void> deleteSession(ChatSession session) async {
    await _storage.deleteChatSession(session.id);
    _chatSessions = await _storage.getChatSessions();

    if (_activeSessionId == session.id) {
      final replacement = _chatSessions.isNotEmpty ? _chatSessions.first : null;
      _activeSessionId = replacement?.id;
      _messages
        ..clear()
        ..addAll(replacement?.messages ?? <ChatMessage>[_welcomeMessage()]);
      _showSuggestions = _messages.length <= 1;
    }

    _notifySafely();
  }

  Future<void> deleteMessage(ChatMessage message) async {
    _messages.remove(message);
    _notifySafely();
    await _persistCurrentSession();
  }

  void copyMessage(BuildContext context, ChatMessage message) {
    Clipboard.setData(ClipboardData(text: message.text));
    showAppSnack(context, 'Copied to clipboard', isSuccess: true);
  }

  String _friendlyError(String error) {
    final lower = error.toLowerCase();
    if (lower.contains('login') ||
        lower.contains('session expired') ||
        lower.contains('auth')) {
      return 'Please login again to continue using AI Tutor.';
    }
    if (lower.contains('network') ||
        lower.contains('socket') ||
        lower.contains('timeout')) {
      return 'Network error. Check your internet connection and retry.';
    }
    if (lower.contains('backend') || lower.contains('server')) {
      return 'Could not reach the backend server. Check backend settings or try again later.';
    }
    return 'Something went wrong. Please try again.';
  }

  void _scrollToBottom({int delay = 0}) {
    Future<void>.delayed(Duration(milliseconds: delay), () {
      if (_disposed || !scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _connectivitySub?.cancel();
    textController.removeListener(_persistDraft);
    textController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
