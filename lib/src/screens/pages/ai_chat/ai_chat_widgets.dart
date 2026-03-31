import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models.dart';
import '../../../services/ai_service.dart';
import '../../../services/connectivity_service.dart';
import '../../../theme.dart';
import '../../../widgets/common.dart';

class AiChatHeader extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onSettings;
  final VoidCallback onHistory;
  final VoidCallback onRegenerate;
  final VoidCallback onCancel;
  final bool sending;
  final NetworkStatus networkStatus;

  const AiChatHeader({
    super.key,
    required this.onClear,
    required this.onSettings,
    required this.onHistory,
    required this.onRegenerate,
    required this.onCancel,
    required this.sending,
    required this.networkStatus,
  });

  @override
  Widget build(BuildContext context) {
    final online = networkStatus != NetworkStatus.offline;
    return GradientHeader(
      title: 'AI Tutor',
      subtitle: 'Ask any question, get instant answers',
      icon: Icons.auto_awesome_rounded,
      colors: AppColors.gradientChat,
      trailing: Wrap(
        spacing: 8,
        children: [
          _HeaderAction(icon: Icons.history_rounded, onTap: onHistory),
          _HeaderAction(icon: Icons.tune_rounded, onTap: onSettings),
          if (!sending)
            _HeaderAction(icon: Icons.refresh_rounded, onTap: onRegenerate),
          _HeaderAction(
            icon: sending ? Icons.stop_circle_outlined : Icons.add_comment_rounded,
            onTap: sending ? onCancel : onClear,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withSafeOpacity(0.2),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  color: online ? const Color(0xFF4ADE80) : AppColors.warningLight,
                  size: 8,
                ),
                const SizedBox(width: 5),
                Text(
                  online ? 'Online' : 'Offline',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withSafeOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class AiChatContextPicker extends StatelessWidget {
  final String selectedSubject;
  final String selectedStyle;
  final String selectedClass;
  final List<String> subjects;
  final List<String> styles;
  final List<String> classes;
  final ValueChanged<String> onSubjectChange;
  final ValueChanged<String> onStyleChange;
  final ValueChanged<String> onClassChange;

  const AiChatContextPicker({
    super.key,
    required this.selectedSubject,
    required this.selectedStyle,
    required this.selectedClass,
    required this.subjects,
    required this.styles,
    required this.classes,
    required this.onSubjectChange,
    required this.onStyleChange,
    required this.onClassChange,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      color: isDark ? AppColors.darkCardAlt : AppColors.lightCardAlt,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subject',
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 6),
          FilterChipRow(
            items: subjects,
            selected: selectedSubject,
            onSelect: onSubjectChange,
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Answer Style',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 6),
                    FilterChipRow(
                      items: styles,
                      selected: selectedStyle,
                      onSelect: onStyleChange,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Class',
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 6),
                  FilterChipRow(
                    items: classes,
                    selected: selectedClass,
                    onSelect: onClassChange,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AiChatHistorySheet extends StatelessWidget {
  final List<ChatSession> sessions;
  final String? activeSessionId;
  final ValueChanged<ChatSession> onRestore;
  final ValueChanged<ChatSession> onDelete;

  const AiChatHistorySheet({
    super.key,
    required this.sessions,
    required this.activeSessionId,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.textMuted.withSafeOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Row(
            children: [
              Text('Chat History', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              Text(
                '${sessions.length} saved',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (sessions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No saved chats yet. Your recent conversations will appear here.',
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sessions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, index) {
                  final session = sessions[index];
                  final active = session.id == activeSessionId;
                  return AppCard(
                    onTap: () => onRestore(session),
                    color: active ? AppColors.primary.withSafeOpacity(0.08) : null,
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary.withSafeOpacity(0.15)
                                : AppColors.success.withSafeOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            active
                                ? Icons.chat_bubble_rounded
                                : Icons.history_rounded,
                            color: active ? AppColors.primary : AppColors.success,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${session.messages.length} messages • ${_formatDate(session.lastUpdated)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => onDelete(session),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime value) {
    final date = value.toLocal();
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class AiChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onCopy;
  final VoidCallback onDelete;
  final VoidCallback? onRetry;

  const AiChatMessageBubble({
    super.key,
    required this.message,
    required this.onCopy,
    required this.onDelete,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMe = message.isMe;
    final isFailed = message.status == ChatMessageStatus.failed;
    final isCancelled = message.status == ChatMessageStatus.cancelled;

    final Color textColor = isMe
        ? Colors.white
        : isFailed
            ? AppColors.error
            : isCancelled
                ? AppColors.warning
                : (isDark ? AppColors.textDark : AppColors.textLight);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: AppColors.gradientChat),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onLongPress: () => _showActions(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.74,
                    ),
                    decoration: BoxDecoration(
                      gradient: isMe
                          ? const LinearGradient(
                              colors: AppColors.gradientPrimary,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isMe
                          ? null
                          : isFailed
                              ? AppColors.error.withSafeOpacity(0.08)
                              : isCancelled
                                  ? AppColors.warning.withSafeOpacity(0.08)
                                  : (isDark
                                      ? AppColors.darkCardAlt
                                      : AppColors.lightCardAlt),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isMe ? 18 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 18),
                      ),
                      border: !isMe
                          ? Border.all(
                              color: isFailed
                                  ? AppColors.error.withSafeOpacity(0.25)
                                  : isCancelled
                                      ? AppColors.warning.withSafeOpacity(0.28)
                                      : (isDark
                                          ? AppColors.darkBorder
                                          : AppColors.lightBorder),
                            )
                          : null,
                    ),
                    child: isMe
                        ? Text(
                            message.text,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          )
                        : SelectableText(
                            message.text,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(message.timestamp),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isFailed && onRetry != null) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: onRetry,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.error.withSafeOpacity(0.1),
                            borderRadius:
                                BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: AppColors.error.withSafeOpacity(0.3),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.refresh_rounded,
                                  size: 11, color: AppColors.error),
                              SizedBox(width: 3),
                              Text(
                                'Retry',
                                style: TextStyle(
                                  color: AppColors.error,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showActions(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withSafeOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: const Text('Copy'),
                onTap: () {
                  Navigator.pop(context);
                  onCopy();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.error),
                title: const Text(
                  'Delete',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) =>
      '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
}

class AiTypingBubble extends StatelessWidget {
  final AnimationController controller;
  final VoidCallback onCancel;

  const AiTypingBubble({
    super.key,
    required this.controller,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: AppColors.gradientChat),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCardAlt : AppColors.lightCardAlt,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        final delay = i * 0.33;
                        final value = ((controller.value + delay) % 1.0);
                        final opacity = value < 0.5
                            ? 0.3 + value * 1.4
                            : 1.0 - (value - 0.5) * 1.4;
                        return Padding(
                          padding: EdgeInsets.only(right: i < 2 ? 5 : 0),
                          child: Opacity(
                            opacity: opacity.clamp(0.3, 1.0),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: onCancel,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.error.withSafeOpacity(0.08),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.error.withSafeOpacity(0.2),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AiSuggestionChips extends StatelessWidget {
  final void Function(String) onTap;

  const AiSuggestionChips({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final suggestions = AiService.suggestedQuestions;
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        itemCount: suggestions.length,
        itemBuilder: (_, index) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onTap(suggestions[index]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withSafeOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: AppColors.primary.withSafeOpacity(0.3),
                ),
              ),
              child: Text(
                suggestions[index],
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AiChatInput extends StatelessWidget {
  final TextEditingController controller;
  final bool sending;
  final void Function([String?]) onSend;
  final String subject;

  const AiChatInput({
    super.key,
    required this.controller,
    required this.sending,
    required this.onSend,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: 'Ask about $subject...',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      borderSide: BorderSide(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 1.5),
                    ),
                    filled: true,
                    fillColor: isDark ? AppColors.darkCardAlt : AppColors.lightBg,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: sending ? null : () => onSend(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: sending
                        ? null
                        : const LinearGradient(
                            colors: AppColors.gradientPrimary,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    color: sending
                        ? AppColors.textMuted.withSafeOpacity(0.2)
                        : null,
                    shape: BoxShape.circle,
                    boxShadow: sending ? null : AppShadows.glow(AppColors.primary),
                  ),
                  child: Center(
                    child: sending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send_rounded,
                            color: Colors.white, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
