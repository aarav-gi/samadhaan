import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

/// Handles all local persistence for Samadhaan.
class LocalStorage {
  LocalStorage._();
  static final LocalStorage _instance = LocalStorage._();
  factory LocalStorage() => _instance;

  static const _keyDarkMode = 'isDarkMode';
  static const _keyOnboardingDone = 'onboarding_done';
  static const _keyPreferences = 'user_preferences';
  static const _keyBookmarks = 'bookmarked_material_ids';
  static const _keyRecentMaterials = 'recent_material_ids';
  static const _keyChatHistory = 'chat_history_sessions';
  static const _keyActiveChatSession = 'active_chat_session_id';
  static const _keyPendingChatDraft = 'pending_chat_draft';
  static const _keyStats = 'local_stats';
  static const _keyDirectChats = 'direct_chat_threads';
  static const _keyNotifications = 'app_notifications';
  static const _keyProgress = 'progress_snapshot';
  static const _keyPermissions = 'app_permissions';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<bool> getDarkMode() async {
    final p = await _prefs;
    return p.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    final p = await _prefs;
    await p.setBool(_keyDarkMode, value);
  }

  Future<bool> isOnboardingDone() async {
    final p = await _prefs;
    return p.getBool(_keyOnboardingDone) ?? false;
  }

  Future<void> setOnboardingDone() async {
    final p = await _prefs;
    await p.setBool(_keyOnboardingDone, true);
  }

  Future<UserPreferences> getUserPreferences() async {
    try {
      final p = await _prefs;
      final json = p.getString(_keyPreferences);
      if (json != null) {
        return UserPreferences.fromJson(
          jsonDecode(json) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return const UserPreferences();
  }

  Future<void> saveUserPreferences(UserPreferences prefs) async {
    final p = await _prefs;
    await p.setString(_keyPreferences, jsonEncode(prefs.toJson()));
  }

  Future<Set<String>> getBookmarkedIds() async {
    final p = await _prefs;
    final list = p.getStringList(_keyBookmarks) ?? [];
    return list.toSet();
  }

  Future<void> toggleBookmark(String materialId) async {
    final p = await _prefs;
    final ids = (p.getStringList(_keyBookmarks) ?? []).toSet();
    if (ids.contains(materialId)) {
      ids.remove(materialId);
    } else {
      ids.add(materialId);
    }
    await p.setStringList(_keyBookmarks, ids.toList());
  }

  Future<bool> isBookmarked(String materialId) async {
    final ids = await getBookmarkedIds();
    return ids.contains(materialId);
  }

  Future<List<String>> getRecentMaterialIds({int limit = 10}) async {
    final p = await _prefs;
    final list = p.getStringList(_keyRecentMaterials) ?? [];
    return list.take(limit).toList();
  }

  Future<void> addRecentMaterial(String materialId) async {
    final p = await _prefs;
    final list = (p.getStringList(_keyRecentMaterials) ?? []).toList();
    list.remove(materialId);
    list.insert(0, materialId);
    if (list.length > 20) list.removeRange(20, list.length);
    await p.setStringList(_keyRecentMaterials, list);
  }

  Future<List<ChatSession>> getChatSessions() async {
    try {
      final p = await _prefs;
      final raw = p.getString(_keyChatHistory);
      if (raw == null || raw.isEmpty) return [];

      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatSession.fromJson)
          .toList()
        ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveChatSession(ChatSession session) async {
    try {
      final p = await _prefs;
      final sessions = await getChatSessions();
      final idx = sessions.indexWhere((s) => s.id == session.id);
      final normalized = session.copyWith(lastUpdated: DateTime.now());
      if (idx >= 0) {
        sessions[idx] = normalized;
      } else {
        sessions.insert(0, normalized);
      }

      final trimmed = sessions.take(20).map((s) => s.toJson()).toList();
      await p.setString(_keyChatHistory, jsonEncode(trimmed));
      await setActiveChatSessionId(normalized.id);
    } catch (_) {}
  }

  Future<void> deleteChatSession(String id) async {
    final p = await _prefs;
    final sessions = await getChatSessions();
    sessions.removeWhere((s) => s.id == id);
    await p.setString(
      _keyChatHistory,
      jsonEncode(sessions.map((s) => s.toJson()).toList()),
    );

    if (await getActiveChatSessionId() == id) {
      final fallback = sessions.isNotEmpty ? sessions.first.id : null;
      await setActiveChatSessionId(fallback);
    }
  }

  Future<String?> getActiveChatSessionId() async {
    final p = await _prefs;
    return p.getString(_keyActiveChatSession);
  }

  Future<void> setActiveChatSessionId(String? sessionId) async {
    final p = await _prefs;
    if (sessionId == null || sessionId.isEmpty) {
      await p.remove(_keyActiveChatSession);
      return;
    }
    await p.setString(_keyActiveChatSession, sessionId);
  }

  Future<String> getPendingChatDraft() async {
    final p = await _prefs;
    return p.getString(_keyPendingChatDraft) ?? '';
  }

  Future<void> setPendingChatDraft(String value) async {
    final p = await _prefs;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      await p.remove(_keyPendingChatDraft);
      return;
    }
    await p.setString(_keyPendingChatDraft, value);
  }

  Future<void> clearPendingChatDraft() async {
    final p = await _prefs;
    await p.remove(_keyPendingChatDraft);
  }

  Future<Map<String, dynamic>> getLocalStats() async {
    try {
      final p = await _prefs;
      final json = p.getString(_keyStats);
      if (json != null) {
        return Map<String, dynamic>.from(jsonDecode(json) as Map);
      }
    } catch (_) {}
    return {};
  }

  Future<void> incrementStat(String key) async {
    final p = await _prefs;
    final stats = await getLocalStats();
    stats[key] = ((stats[key] as int?) ?? 0) + 1;
    await p.setString(_keyStats, jsonEncode(stats));
  }

  Future<void> setLastStudyDate() async {
    final p = await _prefs;
    final stats = await getLocalStats();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = stats['lastStudyDate'] as String?;
    if (lastDate != today) {
      if (lastDate != null) {
        final yesterday = DateTime.now()
            .subtract(const Duration(days: 1))
            .toIso8601String()
            .substring(0, 10);
        if (lastDate == yesterday) {
          stats['studyStreak'] = ((stats['studyStreak'] as int?) ?? 0) + 1;
        } else {
          stats['studyStreak'] = 1;
        }
      } else {
        stats['studyStreak'] = 1;
      }
      stats['lastStudyDate'] = today;
      await p.setString(_keyStats, jsonEncode(stats));
    }
  }

  Future<int> getStudyStreak() async {
    final stats = await getLocalStats();
    return (stats['studyStreak'] as int?) ?? 0;
  }



  Future<List<DirectChatThread>> getDirectChatThreads() async {
    try {
      final p = await _prefs;
      final raw = p.getString(_keyDirectChats);
      if (raw == null || raw.isEmpty) return _seedDirectChatThreads();
      final decoded = jsonDecode(raw);
      if (decoded is! List) return _seedDirectChatThreads();
      final threads = decoded
          .whereType<Map<String, dynamic>>()
          .map(DirectChatThread.fromJson)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return threads.isEmpty ? _seedDirectChatThreads() : threads;
    } catch (_) {
      return _seedDirectChatThreads();
    }
  }

  Future<void> saveDirectChatThreads(List<DirectChatThread> threads) async {
    final p = await _prefs;
    await p.setString(
      _keyDirectChats,
      jsonEncode(threads.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveDirectChatThread(DirectChatThread thread) async {
    final threads = await getDirectChatThreads();
    final index = threads.indexWhere((e) => e.id == thread.id);
    if (index >= 0) {
      threads[index] = thread.copyWith(updatedAt: DateTime.now());
    } else {
      threads.insert(0, thread.copyWith(updatedAt: DateTime.now()));
    }
    await saveDirectChatThreads(threads);
  }

  Future<void> togglePinnedChat(String threadId) async {
    final threads = await getDirectChatThreads();
    final index = threads.indexWhere((e) => e.id == threadId);
    if (index == -1) return;
    threads[index] = threads[index].copyWith(isPinned: !threads[index].isPinned);
    await saveDirectChatThreads(threads);
  }

  Future<List<AppNotificationItem>> getNotifications() async {
    try {
      final p = await _prefs;
      final raw = p.getString(_keyNotifications);
      if (raw == null || raw.isEmpty) return _seedNotifications();
      final decoded = jsonDecode(raw);
      if (decoded is! List) return _seedNotifications();
      final items = decoded
          .whereType<Map<String, dynamic>>()
          .map(AppNotificationItem.fromJson)
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return items.isEmpty ? _seedNotifications() : items;
    } catch (_) {
      return _seedNotifications();
    }
  }

  Future<void> saveNotifications(List<AppNotificationItem> items) async {
    final p = await _prefs;
    await p.setString(_keyNotifications, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<void> markNotificationRead(String id) async {
    final items = await getNotifications();
    final updated = items.map((e) => e.id == id ? e.copyWith(isRead: true) : e).toList();
    await saveNotifications(updated);
  }

  Future<int> getUnreadNotificationCount() async {
    final items = await getNotifications();
    return items.where((e) => !e.isRead).length;
  }

  Future<ProgressSnapshot> getProgressSnapshot() async {
    try {
      final p = await _prefs;
      final raw = p.getString(_keyProgress);
      if (raw == null || raw.isEmpty) return _defaultProgress();
      return ProgressSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return _defaultProgress();
    }
  }

  Future<void> saveProgressSnapshot(ProgressSnapshot snapshot) async {
    final p = await _prefs;
    await p.setString(_keyProgress, jsonEncode(snapshot.toJson()));
  }

  Future<AppPermissionStatus> getPermissionStatus() async {
    try {
      final p = await _prefs;
      final raw = p.getString(_keyPermissions);
      if (raw == null || raw.isEmpty) return const AppPermissionStatus();
      return AppPermissionStatus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppPermissionStatus();
    }
  }

  Future<void> savePermissionStatus(AppPermissionStatus status) async {
    final p = await _prefs;
    await p.setString(_keyPermissions, jsonEncode(status.toJson()));
  }

  List<DirectChatThread> _seedDirectChatThreads() {
    final now = DateTime.now();
    return [
      DirectChatThread(
        id: 'chat-1',
        peerName: 'Aarohi',
        subject: 'Mathematics',
        isOnline: true,
        unreadCount: 3,
        isPinned: true,
        updatedAt: now.subtract(const Duration(minutes: 8)),
        messages: [
          DirectMessage(id: 'm1', text: 'Can you help me revise quadratic equations?', isMe: false, timestamp: now.subtract(const Duration(minutes: 18)), deliveryState: DeliveryState.read),
          DirectMessage(id: 'm2', text: 'Yes, start with discriminant and roots.', isMe: true, timestamp: now.subtract(const Duration(minutes: 14)), deliveryState: DeliveryState.read),
          DirectMessage(id: 'm3', text: 'Great, send me one solved example too.', isMe: false, timestamp: now.subtract(const Duration(minutes: 8)), deliveryState: DeliveryState.delivered),
        ],
      ),
      DirectChatThread(
        id: 'chat-2',
        peerName: 'Kabir',
        subject: 'Physics',
        isOnline: false,
        unreadCount: 0,
        isPinned: false,
        updatedAt: now.subtract(const Duration(hours: 2)),
        messages: [
          DirectMessage(id: 'm4', text: 'Numericals on current electricity were tough today.', isMe: false, timestamp: now.subtract(const Duration(hours: 3)), deliveryState: DeliveryState.read),
          DirectMessage(id: 'm5', text: 'I made short notes. I will share them tonight.', isMe: true, timestamp: now.subtract(const Duration(hours: 2)), deliveryState: DeliveryState.delivered),
        ],
      ),
    ];
  }

  List<AppNotificationItem> _seedNotifications() {
    final now = DateTime.now();
    return [
      AppNotificationItem(
        id: 'n1',
        title: 'Revision reminder',
        body: 'Biology diagrams are due for revision today.',
        type: AppNotificationType.reminder,
        timestamp: now.subtract(const Duration(minutes: 20)),
        ctaLabel: 'Revise now',
      ),
      AppNotificationItem(
        id: 'n2',
        title: 'Friend message',
        body: 'Aarohi replied in your mathematics chat.',
        type: AppNotificationType.message,
        timestamp: now.subtract(const Duration(hours: 1)),
        ctaLabel: 'Open chat',
      ),
      AppNotificationItem(
        id: 'n3',
        title: 'Weak-topic insight',
        body: 'Your accuracy in Electrostatics dropped this week. Practice 5 more MCQs.',
        type: AppNotificationType.insight,
        timestamp: now.subtract(const Duration(hours: 4)),
        ctaLabel: 'See insight',
      ),
      AppNotificationItem(
        id: 'n4',
        title: 'Achievement unlocked',
        body: 'You maintained a 7-day study streak. Keep going.',
        type: AppNotificationType.achievement,
        timestamp: now.subtract(const Duration(days: 1)),
        ctaLabel: 'View badge',
        isRead: true,
      ),
    ];
  }

  ProgressSnapshot _defaultProgress() => const ProgressSnapshot(
        weeklyStudyMinutes: 310,
        weeklyGoalMinutes: 420,
        accuracy: 78.0,
        strongestSubject: 'Mathematics',
        weakestSubject: 'Physics',
        revisionDueCount: 6,
      );

  Future<void> clearUserData() async {
    final p = await _prefs;
    await p.remove(_keyPreferences);
    await p.remove(_keyBookmarks);
    await p.remove(_keyRecentMaterials);
    await p.remove(_keyChatHistory);
    await p.remove(_keyActiveChatSession);
    await p.remove(_keyPendingChatDraft);
    await p.remove(_keyStats);
    await p.remove(_keyDirectChats);
    await p.remove(_keyNotifications);
    await p.remove(_keyProgress);
    await p.remove(_keyPermissions);
  }
}
