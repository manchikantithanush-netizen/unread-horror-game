import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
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

  /// Measures the bottom choice/status dock so the message list can reserve
  /// matching bottom padding — otherwise the newest messages sit behind the
  /// dock with no scroll range to bring them into view.
  final GlobalKey _dockKey = GlobalKey();
  double _dockHeight = 96;

  /// After each frame, sync the dock height into the list padding and keep the
  /// transcript pinned to the latest message.
  void _afterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final size = _dockKey.currentContext?.size;
      if (size != null && (size.height - _dockHeight).abs() > 0.5) {
        setState(() => _dockHeight = size.height);
        // Re-run next frame so the scroll uses the updated extent.
        _afterBuild();
        return;
      }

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
    _afterBuild();

    // Index of the last message sent by "me" — gets the read receipt.
    int lastMine = -1;
    for (var i = 0; i < messages.length; i++) {
      if (messages[i].sender == 'me') lastMine = i;
    }

    // Interleave day separators ("Today" / "Yesterday") with messages so the
    // transcript visibly breaks between in-world days.
    final rows = <_ChatRow>[];
    String? lastDay;
    for (var i = 0; i < messages.length; i++) {
      final d = messages[i].day;
      if (rows.isEmpty || d != lastDay) {
        rows.add(_ChatRow.separator(d, first: rows.isEmpty));
        lastDay = d;
      }
      rows.add(_ChatRow.message(i));
    }

    return Container(
      color: AppColors.chatBg,
      child: Stack(
        children: [
          // Scrolling transcript sits under the translucent nav bar.
          Positioned.fill(
            child: ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(14, topInset + 64, 14, _dockHeight + 12),
              itemCount: rows.length + 1,
              itemBuilder: (context, i) {
                if (i == rows.length) {
                  // The visible chat is always the selected contact, and
                  // isTyping only ever pertains to the active conversation.
                  return game.isTyping
                      ? const Padding(
                          padding: EdgeInsets.only(top: 4, bottom: 8),
                          child: TypingIndicator(),
                        )
                      : const SizedBox(height: 4);
                }

                final row = rows[i];
                if (row.isSeparator) {
                  return _daySeparator(game, row.day, first: row.first);
                }

                final idx = row.messageIndex;
                final m = messages[idx];
                final prev = idx > 0 ? messages[idx - 1] : null;
                final next =
                    idx < messages.length - 1 ? messages[idx + 1] : null;

                // A new day or a switch of speaker starts a fresh bubble group.
                final firstOfGroup =
                    prev?.sender != m.sender || prev?.day != m.day;
                final lastOfGroup =
                    next?.sender != m.sender || next?.day != m.day;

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

  Widget _daySeparator(GameProvider game, String? day, {required bool first}) {
    return Padding(
      // Extra top gap on later days so the break between days reads clearly.
      padding: EdgeInsets.only(top: first ? 0 : 22, bottom: 6),
      child: Center(
        child: RichText(
          text: TextSpan(
            style: AppText.body(
                size: 11.5, color: AppColors.textSecondary, weight: FontWeight.w600),
            children: [
              TextSpan(text: '${_dayLabel(game, day)}  '),
              const TextSpan(
                  text: 'Echo',
                  style: TextStyle(fontWeight: FontWeight.w400)),
            ],
          ),
        ),
      ),
    );
  }

  /// "Today" / "Yesterday" / a weekday-date, relative to the in-world clock.
  String _dayLabel(GameProvider game, String? day) {
    if (day == null) return 'Today';
    final parts = day.split('-');
    if (parts.length != 3) return 'Today';
    final d = DateTime(
        int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final now = game.gameTime;
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(d).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEE, MMM d').format(d);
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
    final bottomInset = MediaQuery.of(context).padding.bottom;

    // Every Ethan line is a pre-written choice box — there is no free-text
    // composer. When there's nothing to pick, show a disabled status dock.
    Widget content;
    if (hasChoices) {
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
      key: _dockKey,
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

  /// When there's nothing to pick, show a realistic (disabled) Echo
  /// composer with the current status as placeholder text.
  Widget _composerPlaceholder(
      GameProvider game, ContactMeta meta, bool isCurrentContact) {
    // During the timed passcode mission, messaging is blocked until it's done.
    if (isCurrentContact && game.isPasscodeMissionActive) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, color: Color(0xFFFF6B6B), size: 16),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Complete the mission first',
              textAlign: TextAlign.center,
              style: AppText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: const Color(0xFFFF6B6B)),
            ),
          ),
        ],
      );
    }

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

/// A single rendered row in the transcript: either a day separator or a
/// message at [messageIndex] in the conversation list.
class _ChatRow {
  final bool isSeparator;
  final String? day; // separator label source
  final bool first; // first separator in the thread (no top gap)
  final int messageIndex;

  const _ChatRow.separator(this.day, {required this.first})
      : isSeparator = true,
        messageIndex = -1;

  const _ChatRow.message(this.messageIndex)
      : isSeparator = false,
        day = null,
        first = false;
}
