import 'package:flutter/material.dart';

import '../../models.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import 'ai_chat/ai_chat_controller.dart';
import 'ai_chat/ai_chat_widgets.dart';

class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage>
    with SingleTickerProviderStateMixin {
  late final AiChatController _controller;
  late final AnimationController _typingController;

  @override
  void initState() {
    super.initState();
    _controller = AiChatController()..initialize();
    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _typingController.dispose();
    super.dispose();
  }

  Future<void> _confirmNewChat() async {
    final shouldClear = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Start new chat?'),
            content: const Text(
              'Current chat will be saved in history and a fresh conversation will start.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('New chat'),
              ),
            ],
          ),
        ) ??
        false;

    if (shouldClear) {
      await _controller.clearChat();
    }
  }

  void _openHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, __) => AiChatHistorySheet(
            sessions: _controller.chatSessions,
            activeSessionId: _controller.activeSessionId,
            onRestore: (session) async {
              Navigator.pop(context);
              await _controller.restoreSession(session);
            },
            onDelete: _controller.deleteSession,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.bootstrapping) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              AiChatHeader(
                onClear: _confirmNewChat,
                onSettings: _controller.toggleContextPicker,
                onHistory: _openHistorySheet,
                onRegenerate: _controller.regenerateLast,
                onCancel: _controller.cancelCurrentResponse,
                sending: _controller.sending,
                networkStatus: _controller.networkStatus,
              ),
              OfflineBanner(
                visible: _controller.networkStatus == NetworkStatus.offline,
              ),
              if (_controller.wasRestored)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: AppColors.info.withSafeOpacity(0.08),
                  child: Row(
                    children: const [
                      Icon(Icons.history_rounded,
                          size: 16, color: AppColors.info),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Previous chat restored. You can continue from where you left off.',
                          style: TextStyle(
                            color: AppColors.info,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeInOut,
                child: _controller.showSubjectPicker
                    ? AiChatContextPicker(
                        selectedSubject: _controller.selectedSubject,
                        selectedStyle: _controller.answerStyle,
                        selectedClass: _controller.selectedClass,
                        subjects: AiChatController.subjects,
                        styles: AiChatController.answerStyles,
                        classes: AiChatController.classes,
                        onSubjectChange: _controller.setSubject,
                        onStyleChange: _controller.setAnswerStyle,
                        onClassChange: _controller.setClassName,
                      )
                    : const SizedBox.shrink(),
              ),
              Expanded(
                child: _controller.messages.isEmpty
                    ? EmptyState(
                        icon: Icons.auto_awesome_rounded,
                        title: 'Your AI Tutor',
                        message: 'Ask me anything about your studies!',
                        iconColor: AppColors.success,
                      )
                    : ListView.builder(
                        controller: _controller.scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        itemCount:
                            _controller.messages.length + (_controller.sending ? 1 : 0),
                        itemBuilder: (ctx, index) {
                          if (_controller.sending &&
                              index == _controller.messages.length) {
                            return AiTypingBubble(
                              controller: _typingController,
                              onCancel: _controller.cancelCurrentResponse,
                            );
                          }

                          final message = _controller.messages[index];
                          return AiChatMessageBubble(
                            message: message,
                            onCopy: () =>
                                _controller.copyMessage(ctx, message),
                            onDelete: () =>
                                _controller.deleteMessage(message),
                            onRetry: (!message.isMe &&
                                    message.status == ChatMessageStatus.failed)
                                ? _controller.retryLast
                                : null,
                          );
                        },
                      ),
              ),
              if (_controller.showSuggestions && _controller.messages.length <= 1)
                AiSuggestionChips(onTap: _controller.send),
              if (_controller.lastError != null &&
                  _controller.lastSentPrompt != null &&
                  !_controller.sending)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: _controller.retryLast,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry last question'),
                    ),
                  ),
                ),
              AiChatInput(
                controller: _controller.textController,
                sending: _controller.sending,
                onSend: _controller.send,
                subject: _controller.selectedSubject,
              ),
            ],
          ),
        );
      },
    );
  }
}
