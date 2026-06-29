import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import 'providers/game_provider.dart';
import 'screens/startup_warning_screen.dart';
import 'screens/cinematic_intro_screen.dart';
import 'screens/start_screen.dart';
import 'screens/boot_screen.dart';
import 'screens/home_screen.dart';
import 'screens/messages_list_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/browser_screen.dart';
import 'screens/phone_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/mail_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/files_screen.dart';
import 'screens/lock_screen.dart';
import 'widgets/objective_banner.dart';
import 'widgets/points_hud.dart';
import 'widgets/pause_menu.dart';
import 'widgets/chapter_title_overlay.dart';
import 'widgets/time_skip_overlay.dart';
import 'widgets/auto_save_indicator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(
    ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: const UnreadApp(),
    ),
  );
}

class UnreadApp extends StatelessWidget {
  const UnreadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UNREAD',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'Roboto',
      ),
      home: const RootView(),
    );
  }
}

class RootView extends StatelessWidget {
  const RootView({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      // Back button toggles the pause menu while playing.
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (game.gamePhase == GamePhase.playing) {
            game.togglePause();
          }
        },
        child: Stack(
          children: [
            Positioned.fill(child: _buildPhase(game)),

            // Chapter title card
            if (game.showChapterTitle)
              Positioned.fill(
                child: ChapterTitleOverlay(
                  title: game.chapterTitle,
                  subtitle: game.chapterSubtitle,
                ).animate().fadeIn(duration: 400.ms),
              ),

            // Time skip overlay
            if (game.showTimeSkip)
              Positioned.fill(
                child: TimeSkipOverlay(
                  target: game.timeSkipTarget,
                  onSkip: game.handleTimeSkip,
                ),
              ),

            // Pause menu
            if (game.showPauseMenu)
              const Positioned.fill(child: PauseMenu()),

            // Auto-save indicator (bottom-right)
            if (game.isSaving)
              Positioned(
                bottom: 32,
                right: 24,
                child:
                    const AutoSaveIndicator().animate().fadeIn().fadeOut(
                          delay: 2700.ms,
                          duration: 300.ms,
                        ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhase(GameProvider game) {
    switch (game.gamePhase) {
      case GamePhase.startupWarning:
        return StartupWarningScreen(onComplete: game.completeWarning);
      case GamePhase.cinematic:
        return CinematicIntroScreen(onComplete: game.completeIntro);
      case GamePhase.start:
        return const StartScreen();
      case GamePhase.booting:
        return BootScreen(onComplete: game.completeBoot);
      case GamePhase.exit:
        return const _ExitScreen();
      case GamePhase.playing:
        return const _PlayingView();
    }
  }
}

class _PlayingView extends StatelessWidget {
  const _PlayingView();

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();

    Widget child;
    switch (game.phoneView) {
      case PhoneView.home:
        child = const HomeScreen();
        break;
      case PhoneView.messagesList:
        child = const MessagesListScreen();
        break;
      case PhoneView.chat:
        child = const ChatScreen();
        break;
      case PhoneView.browser:
        child = const BrowserScreen();
        break;
      case PhoneView.phone:
        child = const PhoneScreen();
        break;
      case PhoneView.gallery:
        child = const GalleryScreen();
        break;
      case PhoneView.notes:
        child = const NotesScreen();
        break;
      case PhoneView.calendar:
        child = const CalendarScreen();
        break;
      case PhoneView.mail:
        child = const MailScreen();
        break;
      case PhoneView.settings:
        child = const SettingsScreen();
        break;
      case PhoneView.files:
        child = const FilesScreen();
        break;
    }

    // Gate the locked apps behind the passcode screen until unlocked.
    if (GameProvider.lockedViews.contains(game.phoneView) &&
        !game.appsUnlocked) {
      child = const LockScreen();
    }

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey('${game.phoneView}-${game.appsUnlocked}'),
              child: child,
            ),
          ),
        ),
        // Objective HUD — banner that retracts into a tappable circle.
        if (!game.showPauseMenu &&
            !game.showChapterTitle &&
            !game.showTimeSkip)
          const Positioned.fill(child: ObjectiveBanner()),

        // Floating pause button (top-right), hidden during overlays.
        if (!game.showPauseMenu &&
            !game.showChapterTitle &&
            !game.showTimeSkip)
          Positioned(
            top: MediaQuery.of(context).padding.top + 6,
            right: 8,
            child: _PauseButton(onTap: game.togglePause),
          ),
        // Points HUD (Charisma / Intuition), tucked under the pause button.
        if (!game.showPauseMenu &&
            !game.showChapterTitle &&
            !game.showTimeSkip)
          Positioned(
            top: MediaQuery.of(context).padding.top + 46,
            right: 8,
            child: const PointsHud(),
          ),
        // Prologue fast-forward button.
        if (!game.hasChapter1Started &&
            game.isIntroComplete &&
            game.minutesUntilChapter1 > 0 &&
            !game.showPauseMenu)
          Positioned(
            bottom: 28,
            left: 0,
            right: 0,
            child: Center(
              child: _FastForwardButton(
                minutes: game.minutesUntilChapter1,
                onTap: game.skipToChapter1,
              ),
            ),
          ),
      ],
    );
  }
}

class _PauseButton extends StatelessWidget {
  final VoidCallback onTap;
  const _PauseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.pause, color: Colors.white70, size: 20),
      ),
    );
  }
}

class _FastForwardButton extends StatelessWidget {
  final int minutes;
  final VoidCallback onTap;
  const _FastForwardButton({required this.minutes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Skip ${minutes}m',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.fast_forward,
                color: Color(0xFFEF4444), size: 22),
          ],
        ),
      ),
    );
  }
}

class _ExitScreen extends StatelessWidget {
  const _ExitScreen();

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    return Container(
      color: Colors.black,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'CONNECTION TERMINATED',
            style: TextStyle(
              color: Color(0xFFDC2626),
              fontSize: 20,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: game.exitToMenu,
            child: const Text(
              'Reconnect',
              style: TextStyle(
                color: Color(0xFF64748B),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
