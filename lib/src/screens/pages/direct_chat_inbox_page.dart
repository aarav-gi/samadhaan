import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

import '../../models.dart';
import '../../services/local_storage.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class DirectChatInboxPage extends StatefulWidget {
  const DirectChatInboxPage({super.key});

  @override
  State<DirectChatInboxPage> createState() => _DirectChatInboxPageState();
}

class _DirectChatInboxPageState extends State<DirectChatInboxPage> {
  final _storage = LocalStorage();
  final _search = TextEditingController();
  List<DirectChatThread> _threads = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await _storage.getDirectChatThreads();
    if (!mounted) return;
    setState(() {
      _threads = items;
      _loading = false;
    });
  }

  Future<void> _togglePin(DirectChatThread thread) async {
    await _storage.togglePinnedChat(thread.id);
    await _load();
    if (!mounted) return;
    showAppSnack(context, thread.isPinned ? 'Removed from pinned chats' : 'Pinned chat', isSuccess: true);
  }

  List<DirectChatThread> get _filtered {
    final q = _search.text.trim().toLowerCase();
    final items = _threads.where((e) {
      if (q.isEmpty) return true;
      return e.peerName.toLowerCase().contains(q) ||
          e.subject.toLowerCase().contains(q) ||
          e.lastMessage.toLowerCase().contains(q);
    }).toList();
    items.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final unread = _threads.fold<int>(0, (sum, item) => sum + item.unreadCount);
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Direct Chats',
            subtitle: unread > 0 ? '$unread unread messages' : 'Stay connected with your study circle',
            icon: Icons.forum_rounded,
            colors: AppColors.gradientChat,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Search chats, subjects, or messages',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () => _search.clear(),
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'No chats found',
                        message: 'Start a private chat and your inbox will appear here.',
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: AppColors.primary,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: _filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final thread = _filtered[i];
                            return AppCard(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => DirectChatThreadPage(thread: thread)),
                              ),
                              child: Row(
                                children: [
                                  Stack(
                                    children: [
                                      CircleAvatar(
                                        radius: 26,
                                        backgroundColor: AppColors.primary.withSafeOpacity(0.12),
                                        child: Text(
                                          thread.peerName.substring(0, 1).toUpperCase(),
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      if (thread.isOnline)
                                        const Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: CircleAvatar(
                                            radius: 6,
                                            backgroundColor: AppColors.success,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                thread.peerName,
                                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                              ),
                                            ),
                                            Text(
                                              DateFormat('hh:mm a').format(thread.updatedAt),
                                              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${thread.subject} • ${thread.lastMessage}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            if (thread.isPinned)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.warning.withSafeOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(999),
                                                ),
                                                child: const Text('Pinned', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                              ),
                                            const Spacer(),
                                            IconButton(
                                              onPressed: () => _togglePin(thread),
                                              icon: Icon(
                                                thread.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                            if (thread.unreadCount > 0)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                                decoration: const BoxDecoration(
                                                  color: AppColors.primary,
                                                  borderRadius: BorderRadius.all(Radius.circular(999)),
                                                ),
                                                child: Text(
                                                  '${thread.unreadCount}',
                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class DirectChatThreadPage extends StatelessWidget {
  final DirectChatThread thread;
  const DirectChatThreadPage({super.key, required this.thread});

  IconData _deliveryIcon(DeliveryState state) {
    switch (state) {
      case DeliveryState.sending:
        return Icons.schedule_rounded;
      case DeliveryState.sent:
        return Icons.check_rounded;
      case DeliveryState.delivered:
        return Icons.done_all_rounded;
      case DeliveryState.read:
        return Icons.mark_chat_read_rounded;
      case DeliveryState.failed:
        return Icons.error_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(thread.peerName),
            Text(
              thread.subject,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.primary.withSafeOpacity(0.08),
            padding: const EdgeInsets.all(12),
            child: Text(
              thread.isOnline ? 'Online now • Replies can feel real-time once backend chat is connected.' : 'Offline • Messages will sync when the user comes online.',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: thread.messages.length,
              itemBuilder: (_, i) {
                final m = thread.messages[i];
                final isMe = m.isMe;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: const BoxConstraints(maxWidth: 320),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primary : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.text,
                          style: TextStyle(color: isMe ? Colors.white : null, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat('hh:mm a').format(m.timestamp),
                              style: TextStyle(
                                color: isMe ? Colors.white70 : AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                            if (isMe) ...[
                              const SizedBox(width: 6),
                              Icon(_deliveryIcon(m.deliveryState), size: 14, color: Colors.white70),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  IconButton(onPressed: () {}, icon: const Icon(Icons.attach_file_rounded)),
                  Expanded(
                    child: TextField(
                      enabled: false,
                      decoration: InputDecoration(
                        hintText: 'Message composer will become active after API chat wiring.',
                        fillColor: AppColors.textMuted.withSafeOpacity(0.08),
                        filled: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}