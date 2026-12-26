import 'dart:async';
import 'package:flutter/material.dart';
import '../companion/companion_response_engine.dart';
import '../theme/app_tokens.dart';
import '../widgets/help_now.dart';

class CompanionPage extends StatefulWidget {
  const CompanionPage({super.key});

  @override
  State<CompanionPage> createState() => _CompanionPageState();
}

class _CompanionPageState extends State<CompanionPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _engine = const CompanionResponseEngine();
  final List<_ChatMessage> _messages = [
    const _ChatMessage(
      text:
          'Hi, I am Bloom—your wellbeing companion. You can talk with me about '
          'your day, sort through a feeling, or plan one small next step.',
      isUser: false,
    ),
  ];
  bool _isReplying = false;

  static const _prompts = [
    'I feel overwhelmed',
    'Help me take a small step',
    'I want to reflect on today',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? suggestedText]) async {
    final text = (suggestedText ?? _controller.text).trim();
    if (text.isEmpty || _isReplying) return;

    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _isReplying = true;
    });
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    final reply = _engine.replyTo(text);
    setState(() {
      _messages.add(_ChatMessage(
        text: reply.text,
        isUser: false,
        isCrisis: reply.isCrisis,
      ));
      _isReplying = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  void _resetChat() {
    setState(() {
      _messages
        ..clear()
        ..add(const _ChatMessage(
          text: 'We can begin again. What is on your mind?',
          isUser: false,
        ));
      _isReplying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        children: [
          _CompanionHeader(onReset: _resetChat),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.contentMaxWidth,
                ),
                child: ListView.builder(
                  controller: _scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  itemCount: _messages.length + (_isReplying ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length) {
                      return const _TypingBubble();
                    }
                    return _MessageBubble(message: _messages[index]);
                  },
                ),
              ),
            ),
          ),
          if (_messages.length == 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                children: [
                  for (final prompt in _prompts) ...[
                    ActionChip(
                      avatar: const Icon(Icons.auto_awesome_outlined, size: 17),
                      label: Text(prompt),
                      onPressed: () => _send(prompt),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                ],
              ),
            ),
          _MessageComposer(
            controller: _controller,
            enabled: !_isReplying,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

class _CompanionHeader extends StatelessWidget {
  const _CompanionHeader({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_florist_rounded,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bloom', style: textTheme.titleMedium),
                Text(
                  'A supportive companion, not a therapist',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Start a new conversation',
            onPressed: onReset,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = message.isCrisis
        ? scheme.errorContainer
        : message.isUser
            ? scheme.primary
            : scheme.surface;
    final foreground = message.isCrisis
        ? scheme.onErrorContainer
        : message.isUser
            ? scheme.onPrimary
            : scheme.onSurface;

    return Semantics(
      label: '${message.isUser ? 'You' : 'Bloom'} said: ${message.text}',
      child: Align(
        alignment:
            message.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 540),
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppRadii.lg),
              topRight: const Radius.circular(AppRadii.lg),
              bottomLeft: Radius.circular(message.isUser ? AppRadii.lg : 4),
              bottomRight: Radius.circular(message.isUser ? 4 : AppRadii.lg),
            ),
            border: message.isUser
                ? null
                : Border.all(
                    color: message.isCrisis
                        ? scheme.error.withValues(alpha: 0.6)
                        : scheme.outlineVariant,
                  ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message.text, style: TextStyle(color: foreground, height: 1.4)),
              if (message.isCrisis) ...[
                const SizedBox(height: AppSpacing.xs),
                TextButton.icon(
                  onPressed: () => showHelpNowSheet(context),
                  icon: Icon(
                    Icons.health_and_safety_outlined,
                    size: 18,
                    color: scheme.onErrorContainer,
                  ),
                  label: Text(
                    'Open Get help now',
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: Chip(
          avatar: SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: Text('Bloom is thinking...'),
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        10 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Align(
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.contentMaxWidth,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: 'Share what is on your mind...',
                    labelText: 'Message Bloom',
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Semantics(
                button: true,
                label: 'Send message',
                child: IconButton.filled(
                  tooltip: 'Send message',
                  onPressed: enabled ? onSend : null,
                  icon: const Icon(Icons.arrow_upward),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isUser,
    this.isCrisis = false,
  });

  final String text;
  final bool isUser;
  final bool isCrisis;
}
