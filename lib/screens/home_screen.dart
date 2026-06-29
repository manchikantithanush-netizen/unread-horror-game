import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../data/contacts.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _prevTick = 0;
  bool _showBanner = false;
  String? _bannerContactId;

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    // Flash a banner when a message lands while we're on the home screen.
    if (game.incomingTick != _prevTick) {
      _prevTick = game.incomingTick;
      if (game.totalUnread > 0 && game.lastIncomingContactId != null) {
        _bannerContactId = game.lastIncomingContactId;
        _showBanner = true;
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted) setState(() => _showBanner = false);
        });
      }
    }

    final time = game.gameTime;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: game.wallpaper.colors,
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 24),
                // Clock widget
                Text(
                  DateFormat('h:mm').format(time),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 72,
                    fontWeight: FontWeight.w200,
                    letterSpacing: -2,
                  ),
                ),
                Text(
                  DateFormat('EEEE, MMMM d').format(time),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 36),
                // App grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: GridView.count(
                      crossAxisCount: 4,
                      mainAxisSpacing: 22,
                      crossAxisSpacing: 12,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _CalendarIcon(
                          time: time,
                          onTap: () => game.openApp('calendar'),
                        ),
                        _AppIcon(
                          icon: Icons.access_time_filled,
                          label: 'Clock',
                          color: const Color(0xFF1C1C1E),
                        ),
                        _AppIcon(
                          icon: Icons.sticky_note_2,
                          label: 'Notes',
                          color: const Color(0xFFFFC93C),
                          onTap: () => game.openApp('notes'),
                        ),
                        _AppIcon(
                          icon: Icons.settings,
                          label: 'Settings',
                          color: const Color(0xFF64748B),
                          onTap: () => game.openApp('settings'),
                        ),
                        _AppIcon(
                          icon: Icons.photo,
                          label: 'Photos',
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFFD25A),
                              Color(0xFFFF8A65),
                              Color(0xFFEC4899),
                            ],
                          ),
                          onTap: () => game.openApp('gallery'),
                        ),
                        _AppIcon(
                          icon: Icons.mail,
                          label: 'Mail',
                          color: const Color(0xFF3B82F6),
                          onTap: () => game.openApp('mail'),
                        ),
                        _AppIcon(
                          icon: Icons.explore,
                          label: 'Browser',
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF52B7FF),
                              Color(0xFF0A84FF),
                              Color(0xFF0066FF),
                            ],
                          ),
                          onTap: () => game.openApp('browser'),
                        ),
                        _AppIcon(
                          icon: Icons.folder,
                          label: 'Files',
                          color: const Color(0xFF38BDF8),
                          onTap: () => game.openApp('files'),
                        ),
                      ],
                    ),
                  ),
                ),
                // Dock — frosted glass over the wallpaper.
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Frosted(
                    blur: 30,
                    tint: Colors.white.withValues(alpha: 0.12),
                    radius: BorderRadius.circular(34),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                        width: 0.5),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _AppIcon(
                            icon: Icons.phone,
                            color: const Color(0xFF22C55E),
                            onTap: () => game.openApp('phone'),
                          ),
                          _AppIcon(
                            icon: Icons.chat_bubble,
                            color: const Color(0xFF3B82F6),
                            badge: game.totalUnread,
                            onTap: () => game.openApp('messages'),
                          ),
                          _AppIcon(
                            icon: Icons.music_note,
                            color: const Color(0xFFEF4444),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Notification banner — reflects whoever actually just messaged.
            if (_showBanner && _bannerContactId != null)
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: _NotificationBanner(
                  key: ValueKey(game.incomingTick),
                  meta: contactMetadata[_bannerContactId!],
                  preview: _bannerPreview(game, _bannerContactId!),
                  onTap: () {
                    setState(() => _showBanner = false);
                    game.selectContact(_bannerContactId!);
                  },
                  onDismiss: () => setState(() => _showBanner = false),
                ).animate().slideY(begin: -1.5, end: 0, duration: 350.ms).fadeIn(),
              ),
          ],
        ),
      ),
    );
  }

  /// The latest line in a conversation, used as the banner's preview text.
  String _bannerPreview(GameProvider game, String contactId) {
    final msgs = game.conversations[contactId];
    if (msgs == null || msgs.isEmpty) return 'New message';
    return msgs.last.text;
  }
}

class _AppIcon extends StatelessWidget {
  final IconData icon;
  final String? label;
  final Color? color;
  final Gradient? gradient;
  final int badge;
  final VoidCallback? onTap;

  const _AppIcon({
    required this.icon,
    this.label,
    this.color,
    this.gradient,
    this.badge = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color,
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3)),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              if (badge > 0)
                Positioned(
                  top: -5,
                  right: -5,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      '$badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (label != null) ...[
            const SizedBox(height: 5),
            Text(
              label!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CalendarIcon extends StatelessWidget {
  final DateTime time;
  final VoidCallback? onTap;
  const _CalendarIcon({required this.time, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat('EEE').format(time).toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFEF4444),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${time.day}',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Calendar',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
      ),
    );
  }
}

class _NotificationBanner extends StatefulWidget {
  final ContactMeta? meta;
  final String preview;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationBanner({
    super.key,
    required this.meta,
    required this.preview,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  State<_NotificationBanner> createState() => _NotificationBannerState();
}

class _NotificationBannerState extends State<_NotificationBanner> {
  // Vertical drag offset; only allowed to move upward (negative).
  double _dy = 0;

  void _onDragUpdate(DragUpdateDetails d) {
    setState(() {
      _dy = (_dy + d.delta.dy).clamp(-200.0, 0.0);
    });
  }

  void _onDragEnd(DragEndDetails d) {
    final flungUp = (d.primaryVelocity ?? 0) < -250;
    if (_dy < -28 || flungUp) {
      widget.onDismiss();
    } else {
      setState(() => _dy = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = widget.meta;
    final name = meta?.name ?? 'Message';
    final initial = meta?.initial ?? '?';
    final colors = (meta?.avatarColors.isNotEmpty ?? false)
        ? meta!.avatarColors
        : const [Color(0xFF3B82F6)];
    final gradient = colors.length == 1
        ? LinearGradient(colors: [colors.first, colors.first])
        : LinearGradient(colors: colors);

    return Transform.translate(
      offset: Offset(0, _dy),
      child: GestureDetector(
        onTap: widget.onTap,
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black54, blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Frosted(
            blur: 30,
            tint: Colors.white.withValues(alpha: 0.16),
            radius: BorderRadius.circular(20),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.18), width: 0.5),
            child: Padding(
              padding: const EdgeInsets.all(13),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: gradient,
                    ),
                    child: Text(initial,
                        style: AppText.body(
                            size: 16, weight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MESSAGES',
                            style: AppText.body(
                                size: 10.5,
                                weight: FontWeight.w600,
                                color: Colors.white70,
                                spacing: 0.5)),
                        const SizedBox(height: 2),
                        Text(name,
                            style: AppText.body(
                                size: 15, weight: FontWeight.w700)),
                        Text(widget.preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(
                                size: 13.5, color: Colors.white70)),
                      ],
                    ),
                  ),
                  Text('now',
                      style:
                          AppText.body(size: 12, color: Colors.white60)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
