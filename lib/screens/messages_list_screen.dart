import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../data/contacts.dart';
import '../theme/app_theme.dart';

class MessagesListScreen extends StatelessWidget {
  const MessagesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      color: AppColors.listBg,
      child: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(0, topInset + 96, 0, 24),
              children: [
                // Large title + search live in the scroll view, iOS-style.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Text(
                    'Messages',
                    style: AppText.body(
                        size: 32, weight: FontWeight.w700, spacing: -0.5),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search,
                            color: AppColors.textSecondary, size: 19),
                        const SizedBox(width: 6),
                        Text('Search',
                            style: AppText.body(
                                size: 16, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
                if (game.addedContacts.isEmpty)
                  _emptyState()
                else
                  for (final id in game.addedContacts) _row(context, game, id),
              ],
            ),
          ),

          // Frosted nav bar with the back chevron.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Frosted(
              blur: 24,
              border: const Border(
                  bottom: BorderSide(color: AppColors.separator, width: 0.5)),
              child: Padding(
                padding: EdgeInsets.only(
                    top: topInset, left: 4, right: 12, bottom: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: game.goHome,
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: AppColors.blue, size: 20),
                    ),
                    Text('Messages',
                        style:
                            AppText.body(size: 17, weight: FontWeight.w600)),
                    const Spacer(),
                    const Icon(Icons.edit_square,
                        color: AppColors.blue, size: 22),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 90),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.chat_bubble_outline,
                size: 46, color: AppColors.textTertiary.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Text('No Messages',
                style:
                    AppText.body(size: 17, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Add a contact to start a conversation.',
                style:
                    AppText.body(size: 13.5, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, GameProvider game, String id) {
    final meta = contactMetadata[id]!;
    final msgs = game.conversations[id] ?? [];
    final last = msgs.isNotEmpty ? msgs.last : null;
    final unread = game.unreadCounts[id] ?? 0;

    return InkWell(
      onTap: () => game.selectContact(id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Unread dot in the iOS gutter.
            SizedBox(
              width: 14,
              child: unread > 0
                  ? Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            _Avatar(meta: meta),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(size: 16, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      last?.text ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        size: 14.5,
                        height: 1.25,
                        color: unread > 0
                            ? const Color(0xFFC7C7CC)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  last?.timestamp ?? '',
                  style: AppText.body(
                      size: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                Icon(Icons.chevron_right,
                    color: AppColors.textTertiary.withValues(alpha: 0.7),
                    size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final ContactMeta meta;
  const _Avatar({required this.meta});

  @override
  Widget build(BuildContext context) {
    final colors = meta.avatarColors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 50,
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.length == 1 ? colors.first : null,
            gradient: colors.length > 1
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors,
                  )
                : null,
          ),
          child: Text(
            meta.initial,
            style: AppText.body(size: 20, weight: FontWeight.w600),
          ),
        ),
        if (meta.isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.listBg, width: 2.5),
              ),
            ),
          ),
      ],
    );
  }
}
