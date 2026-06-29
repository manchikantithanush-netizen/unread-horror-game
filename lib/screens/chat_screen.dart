import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../data/contacts.dart';
import '../data/story.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scroll = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final contactId = game.selectedContactId;
    final meta = contactMetadata[contactId] ?? contactMetadata['sally']!;
    final messages = game.conversations[contactId] ?? [];

    final node = fullStory[game.currentNodeId];
    final nodeContact = node?.contactId ?? 'sally';
    final isCurrentContact = nodeContact == contactId;

    final topInset = MediaQuery.of(context).padding.top;
    _scrollToBottom();

    // Index of the last message sent by "me" — gets the read receipt.
    int lastMine = -1;
    for (var i = 0; i < messages.length; i++) {
      if (messages[i].sender == 'me') lastMine = i;
    }

    return Container(
      color: AppColors.chatBg,
      child: Stack(
        children: [
          // Scrolling transcript sits under the translucent nav bar.
          Positioned.fill(
            child: ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(14, topInset + 64, 14, 8),
              itemCount: messages.length + 2,
              itemBuilder: (context, i) {
                if (i == 0) return _dateStamp(game);
                if (i == messages.length + 1) {
                  // The visible chat is always the selected contact, and
                  // isTyping only ever pertains to the active conversation.
                  return game.isTyping
                      ? const Padding(
                          padding: EdgeInsets.only(top: 4, bottom: 8),
                          child: TypingIndicator(),
                        )
                      : const SizedBox(height: 4);
                }
                final idx = i - 1;
                final m = messages[idx];
                final prev = idx > 0 ? messages[idx - 1] : null;
                final next =
                    idx < messages.length - 1 ? messages[idx + 1] : null;

                final firstOfGroup = prev?.sender != m.sender;
                final lastOfGroup = next?.sender != m.sender;

                return Padding(
                  padding: EdgeInsets.only(
                    top: firstOfGroup ? 10 : 2,
                    bottom: 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ChatBubble(
                        text: m.text,
                        isMe: m.sender == 'me',
                        tail: lastOfGroup,
                      ),
                      if (idx == lastMine && lastOfGroup) _receipt(),
                    ],
                  ),
                ).animate().fadeIn(duration: 220.ms).moveY(begin: 8, end: 0);
              },
            ),
          ),

          // Frosted nav bar.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _header(game, meta, topInset),
          ),

          // Frosted choice / status dock.
          Align(
            alignment: Alignment.bottomCenter,
            child: _choiceArea(game, meta, isCurrentContact),
          ),
        ],
      ),
    );
  }

  Widget _dateStamp(GameProvider game) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Center(
        child: RichText(
          text: TextSpan(
            style: AppText.body(
                size: 11.5, color: AppColors.textSecondary, weight: FontWeight.w600),
            children: const [
              TextSpan(text: 'Today  '),
              TextSpan(
                  text: 'Echo',
                  style: TextStyle(fontWeight: FontWeight.w400)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receipt() {
    return Padding(
      padding: const EdgeInsets.only(top: 3, right: 4),
      child: Text(
        'Delivered',
        textAlign: TextAlign.right,
        style: AppText.body(
            size: 11, color: AppColors.textTertiary, weight: FontWeight.w500),
      ),
    );
  }

  Widget _header(GameProvider game, ContactMeta meta, double topInset) {
    return Frosted(
      blur: 24,
      tint: const Color(0xCC0A0A0C),
      border: const Border(
          bottom: BorderSide(color: AppColors.separator, width: 0.5)),
      child: Padding(
        padding: EdgeInsets.only(top: topInset, left: 4, right: 12, bottom: 8),
        child: Row(
          children: [
            IconButton(
              onPressed: () => game.setPhoneView(PhoneView.messagesList),
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: AppColors.blue, size: 20),
            ),
            _miniAvatar(meta),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meta.name,
                    style: AppText.body(size: 16, weight: FontWeight.w600),
                  ),
                  if (meta.isOnline)
                    Text('Active now',
                        style: AppText.body(
                            size: 11.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.videocam, color: AppColors.blue, size: 26),
            const SizedBox(width: 18),
            const Icon(Icons.call, color: AppColors.blue, size: 21),
          ],
        ),
      ),
    );
  }

  Widget _miniAvatar(ContactMeta meta) {
    final colors = meta.avatarColors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.length == 1 ? colors.first : null,
            gradient: colors.length > 1
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors)
                : null,
          ),
          child: Text(meta.initial,
              style: AppText.body(size: 16, weight: FontWeight.w600)),
        ),
        if (meta.isOnline)
          Positioned(
            bottom: -1,
            right: -1,
            child: Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.black, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _choiceArea(
      GameProvider game, ContactMeta meta, bool isCurrentContact) {
    final hasChoices = isCurrentContact && game.currentChoices.isNotEmpty;
    // The opening hands Ethan a set of pre-written boxes to pick from.
    final messageOptions = game.firstMessageOptions;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    Widget content;
    if (messageOptions.isNotEmpty) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < messageOptions.length; i++)
            _optionBox(messageOptions[i], i,
                () => game.sendPlayerMessage(messageOptions[i])),
        ],
      );
    } else if (hasChoices) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < game.currentChoices.length; i++)
            _choiceButton(game, i),
        ],
      );
    } else {
      content = _composerPlaceholder(game, meta, isCurrentContact);
    }

    return Frosted(
      blur: 26,
      tint: const Color(0xE60A0A0C),
      border: const Border(
          top: BorderSide(color: AppColors.separator, width: 0.5)),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(14, 12, 14, 12 + bottomInset),
        child: content,
      ),
    );
  }

  /// A pre-written message box the player taps to send.
  Widget _optionBox(String text, int i, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xFF1C1C1E),
            foregroundColor: AppColors.textPrimary,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.hairline, width: 0.5),
            ),
          ),
          child: Text(text, style: AppText.body(size: 15, height: 1.3)),
        ),
      ).animate().fadeIn(delay: (i * 70).ms).moveY(begin: 10, end: 0),
    );
  }

  /// When there's nothing to pick, show a realistic (disabled) Echo
  /// composer with the current status as placeholder text.
  Widget _composerPlaceholder(
      GameProvider game, ContactMeta meta, bool isCurrentContact) {
    final status = isCurrentContact && game.isTyping
        ? '${meta.name} is typing…'
        : isCurrentContact
            ? 'Waiting for reply…'
            : 'Echo';
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.hairline, width: 1),
            ),
            child: Text(
              status,
              style: AppText.body(size: 15, color: AppColors.textSecondary),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.arrow_upward,
            color: AppColors.textTertiary.withValues(alpha: 0.6), size: 22),
      ],
    );
  }

  Widget _choiceButton(GameProvider game, int i) {
    final choice = game.currentChoices[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          onPressed: () => game.handleChoice(choice),
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xFF1C1C1E),
            foregroundColor: AppColors.textPrimary,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.hairline, width: 0.5),
            ),
          ),
          child: Text(
            choice.text,
            style: AppText.body(size: 15, height: 1.3),
          ),
        ),
      ).animate().fadeIn(delay: (i * 70).ms).moveY(begin: 10, end: 0),
    );
  }
}
