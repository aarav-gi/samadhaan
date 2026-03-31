import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models.dart';
import '../../services/local_storage.dart';
import '../../theme.dart';
import '../../widgets/common.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _storage = LocalStorage();
  bool _loading = true;
  List<AppNotificationItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _storage.getNotifications();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _markAllRead() async {
    final updated = _items.map((e) => e.copyWith(isRead: true)).toList();
    await _storage.saveNotifications(updated);
    if (!mounted) return;
    setState(() => _items = updated);
    showAppSnack(context, 'All notifications marked as read', isSuccess: true);
  }

  Future<void> _openItem(AppNotificationItem item) async {
    await _storage.markNotificationRead(item.id);
    await _load();
    if (!mounted) return;
    showAppSnack(context, item.ctaLabel, isSuccess: true);
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((e) => !e.isRead).length;
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            title: 'Notifications',
            subtitle: unread > 0 ? '$unread unread updates for you' : 'You are all caught up',
            icon: Icons.notifications_active_rounded,
            colors: AppColors.gradientSecondary,
            trailing: TextButton(
              onPressed: _items.isEmpty ? null : _markAllRead,
              child: const Text('Mark all', style: TextStyle(color: Colors.white)),
            ),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? const EmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'No notifications',
                        message: 'Updates about reminders, messages, and insights will appear here.',
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: AppColors.primary,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final item = _items[i];
                            return AppCard(
                              onTap: () => _openItem(item),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _TypeIcon(type: item.type),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                item.title,
                                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                              ),
                                            ),
                                            if (!item.isRead)
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.primary,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(item.body),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Text(
                                              DateFormat('dd MMM, hh:mm a').format(item.timestamp),
                                              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                                            ),
                                            const Spacer(),
                                            Text(
                                              item.ctaLabel,
                                              style: const TextStyle(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w700,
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

class _TypeIcon extends StatelessWidget {
  final AppNotificationType type;
  const _TypeIcon({required this.type});

  @override
  Widget build(BuildContext context) {
    late final IconData icon;
    late final Color color;
    switch (type) {
      case AppNotificationType.reminder:
        icon = Icons.alarm_rounded;
        color = AppColors.warning;
        break;
      case AppNotificationType.achievement:
        icon = Icons.workspace_premium_rounded;
        color = AppColors.success;
        break;
      case AppNotificationType.message:
        icon = Icons.mark_chat_unread_rounded;
        color = AppColors.primary;
        break;
      case AppNotificationType.insight:
        icon = Icons.insights_rounded;
        color = AppColors.info;
        break;
      case AppNotificationType.system:
        icon = Icons.info_rounded;
        color = AppColors.textMuted;
        break;
    }

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color),
    );
  }
}
