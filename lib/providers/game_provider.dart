import 'dart:async';
import 'dart:math';
import 'dart:ui' show Color;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/message.dart';
import '../models/choice.dart';
import '../data/contacts.dart';
import '../data/story.dart';
import '../services/save_service.dart';
import '../services/audio_service.dart';

/// A selectable home-screen wallpaper (a vertical gradient).
class Wallpaper {
  final String name;
  final List<Color> colors;
  const Wallpaper(this.name, this.colors);
}

const List<Wallpaper> kWallpapers = [
  Wallpaper('Midnight', [Color(0xFF1E1B4B), Color(0xFF312E5F), Color(0xFF0F0A24)]),
  Wallpaper('Abyss', [Color(0xFF0B1220), Color(0xFF0A0A0F), Color(0xFF000000)]),
  Wallpaper('Void', [Color(0xFF11131A), Color(0xFF05060A), Color(0xFF000000)]),
  Wallpaper('Ember', [Color(0xFF2A0A0A), Color(0xFF1A0606), Color(0xFF000000)]),
  Wallpaper('Pine', [Color(0xFF0C1F14), Color(0xFF071109), Color(0xFF000000)]),
  Wallpaper('Slate', [Color(0xFF1F2937), Color(0xFF111827), Color(0xFF030712)]),
];

/// The two currencies the player spends to unlock hints.
enum PointType { charisma, intuition }

enum GamePhase { startupWarning, cinematic, start, booting, playing, exit }

enum PhoneView {
  home,
  messagesList,
  chat,
  browser,
  phone,
  gallery,
  notes,
  calendar,
  mail,
  settings,
  files,
}

/// Scripted opening beats for the redesigned story. Drives objectives and
/// which interactions are unlocked.
enum OnboardingStep { none, intro, addContact, firstMessage, done }

enum TimeSkipTarget { morning, evening }

class GameProvider extends ChangeNotifier {
  final _random = Random();
  final _audio = AudioService.instance;

  // --- Core state ---
  GamePhase gamePhase = GamePhase.startupWarning;
  PhoneView phoneView = PhoneView.home;
  String selectedContactId = 'sally';

  // Start at 9:00 PM, Oct 31 2023.
  DateTime gameTime = DateTime(2023, 10, 31, 21, 0);

  Map<String, List<Message>> conversations = initialConversations();
  Map<String, int> unreadCounts = {'sally': 1, 'mom': 0, 'mark': 0, 'pizza': 0};

  // Story engine state
  String currentNodeId = 'start';
  Set<String> completedNodes = {};
  bool isTyping = false;
  List<Choice> currentChoices = [];
  bool _processing = false;

  // Chapter flags
  bool hasChapter1Started = false;
  bool hasChapter2Started = false;
  bool hasChapter3Started = false;

  // Transition guards (BUG FIX #3: plain fields, reset on chapter select)
  bool _transitioning1 = false;
  bool _transitioning2 = false;
  bool _transitioning3 = false;
  bool _savedCh1 = false;
  bool _savedCh2 = false;
  bool _savedCh3 = false;
  bool _savedCh3End = false;

  /// Guards the one-shot Chapter 1 closing fade (new story).
  bool _ch1Finished = false;

  // Overlays
  bool showChapterTitle = false;
  String chapterTitle = 'CHAPTER 1';
  String chapterSubtitle = '"after 10"';
  bool showTimeSkip = false;
  TimeSkipTarget timeSkipTarget = TimeSkipTarget.morning;
  bool isSaving = false;
  bool showPauseMenu = false;

  /// Increments whenever a message arrives while the player isn't looking at
  /// that chat — the home screen watches this to flash a notification banner.
  int incomingTick = 0;

  /// The contact whose message triggered the most recent notification banner.
  /// Drives the banner's avatar, name and preview text.
  String? lastIncomingContactId;

  // --- In-world phone settings ---
  bool airplaneMode = false;
  bool wifiOn = true;
  bool bluetoothOn = false;
  bool soundsOn = true;

  /// Index into [kWallpapers] for the home-screen background.
  int wallpaperIndex = 0;
  Wallpaper get wallpaper => kWallpapers[wallpaperIndex];

  /// Photos, Notes, Calendar, Mail and Files are passcode-locked until the
  /// player finds the device's leaked passcode (in the Browser). Once unlocked
  /// it stays unlocked for the rest of the playthrough.
  bool appsUnlocked = false;

  /// The passcode that lifts the lock — leaked online for this exact model.
  static const String appPasscode = 'Apache2021';

  // --- Manual chat-open gates ---
  //
  // Certain Day 2 beats must NOT auto-open the other person's thread. Instead
  // the story parks on the node and an objective tells the player to open that
  // chat themselves; opening it releases the gate and the node plays.
  //   value = [contactId, objective title, objective detail]
  static const Map<String, List<String>> _chatGates = {
    'D2_N5': [
      'sally',
      'Message Sally',
      "Mark sent her number — open Sally's chat and say hi",
    ],
    'D2_N14': [
      'sally',
      "Tell Sally you're in",
      "The phone's unlocked now — go back to Sally's chat",
    ],
    'D2_N18': [
      'mark',
      'Fill Mark in',
      "Open Mark's chat and tell him how it went",
    ],
  };

  /// When set, the story is paused until the player opens this contact's chat.
  String? awaitingChatContactId;

  /// True while the timed passcode mission is running (apps still locked).
  /// The chat composer uses this to block further messaging until it's done.
  bool get isPasscodeMissionActive =>
      currentNodeId == 'D2_N12_MISSION' && !appsUnlocked;

  /// Which phone views sit behind the lock.
  static const Set<PhoneView> lockedViews = {
    PhoneView.gallery,
    PhoneView.notes,
    PhoneView.calendar,
    PhoneView.mail,
    PhoneView.files,
  };

  /// Returns true if [input] is the correct passcode (and unlocks the apps).
  bool tryUnlockApps(String input) {
    if (input.trim() == appPasscode) {
      appsUnlocked = true;

      // If this unlock completes the Chapter 1 passcode mission, score the
      // intuition timer. The player STAYS in the just-unlocked app so they can
      // see they're in; the Sally payoff (D2_N14) is parked behind a "go tell
      // her" objective and only plays once they reopen her chat.
      if (currentNodeId == 'D2_N12_MISSION') {
        resolveIntuitionTask('find_passcode');
        _clearObjective();
        _goToNode('D2_N14');
      }

      notifyListeners();
      return true;
    }
    return false;
  }

  // --- Points system (currency for unlocking hints) ---
  //
  // Two pools the player builds up during play:
  //   • Charisma  — earned by picking dialogue that impresses someone. Each
  //                 charisma award is a fixed amount (10).
  //   • Intuition — earned by completing detective / investigation work, scored
  //                 on how fast it was done (real-time):
  //                   < 2 min → 50,  < 3 min → 30,  < 5 min → 10,  else 0.
  //
  // NOTE: where these are awarded is intentionally NOT wired up yet — call the
  // public methods below from the specific story beats when ready.

  int charismaPoints = 0;
  int intuitionPoints = 0;

  /// Fixed amount granted by a single charisma-earning choice.
  static const int charismaAward = 10;

  // Real-time thresholds for intuition scoring.
  static const Duration intuitionGoldUnder = Duration(minutes: 2); // 50 pts
  static const Duration intuitionSilverUnder = Duration(minutes: 3); // 30 pts
  static const Duration intuitionBronzeUnder = Duration(minutes: 5); // 10 pts

  /// Open intuition timers keyed by a task id (wall-clock start times).
  final Map<String, DateTime> _intuitionStarts = {};

  /// Transient HUD feedback: bumped each time points are gained so the overlay
  /// can flash a "+N" for the right pool.
  int pointsTick = 0;
  int lastPointsAmount = 0;
  PointType? lastPointsType;

  /// Award charisma points (defaults to the fixed [charismaAward]).
  void awardCharisma([int amount = charismaAward]) {
    if (amount <= 0) return;
    charismaPoints += amount;
    _flashPoints(PointType.charisma, amount);
    notifyListeners();
  }

  /// Directly add intuition points (when you already know the amount).
  void addIntuition(int amount) {
    if (amount <= 0) return;
    intuitionPoints += amount;
    _flashPoints(PointType.intuition, amount);
    notifyListeners();
  }

  /// Begin timing an intuition task. Call when the investigation starts.
  void startIntuitionTask(String taskId) {
    _intuitionStarts[taskId] = DateTime.now();
  }

  /// Whether a task is currently being timed.
  bool isIntuitionTaskRunning(String taskId) =>
      _intuitionStarts.containsKey(taskId);

  /// How many intuition points a duration is worth.
  int intuitionForDuration(Duration d) {
    if (d < intuitionGoldUnder) return 50;
    if (d < intuitionSilverUnder) return 30;
    if (d < intuitionBronzeUnder) return 10;
    return 0;
  }

  /// Resolve a timed task: award intuition based on how fast it was completed
  /// and return the amount granted. No-op (returns 0) if it was never started.
  int resolveIntuitionTask(String taskId) {
    final start = _intuitionStarts.remove(taskId);
    if (start == null) return 0;
    final amount = intuitionForDuration(DateTime.now().difference(start));
    if (amount > 0) addIntuition(amount);
    return amount;
  }

  void _flashPoints(PointType type, int amount) {
    lastPointsType = type;
    lastPointsAmount = amount;
    pointsTick++;
  }

  void setWallpaper(int i) {
    if (i < 0 || i >= kWallpapers.length) return;
    wallpaperIndex = i;
    notifyListeners();
  }

  /// The Wi-Fi network the phone reports it's joined to (matches the leftover
  /// staff note in Notes).
  static const String wifiNetwork = 'GATEHOUSE_5';

  void setAirplaneMode(bool v) {
    airplaneMode = v;
    if (v) {
      wifiOn = false;
      bluetoothOn = false;
    }
    notifyListeners();
  }

  void setWifi(bool v) {
    wifiOn = v;
    if (v) airplaneMode = false;
    notifyListeners();
  }

  void setBluetooth(bool v) {
    bluetoothOn = v;
    if (v) airplaneMode = false;
    notifyListeners();
  }

  void setSounds(bool v) {
    soundsOn = v;
    _audio.muted = !v;
    notifyListeners();
  }

  // --- Onboarding / objectives (redesigned opening) ---
  OnboardingStep onboardingStep = OnboardingStep.none;

  /// Contacts that currently exist on the phone (drive the Messages list).
  /// A fresh phone starts empty; Mark is the first one the player adds.
  List<String> addedContacts = [];

  /// The save slot this playthrough autosaves into.
  String? activeSaveId;

  String? objectiveTitle;
  String? objectiveDetail;
  bool objectiveExpanded = false;
  bool get hasObjective => objectiveTitle != null;

  /// Mark's number, the puzzle for the first objective.
  static const String markNumberDigits = '4155550182';
  static const String markNumberFormatted = '(415) 555-0182';

  bool get isMarkAdded => addedContacts.contains('mark');

  Timer? _clockTimer;
  Timer? _introTimer;
  Timer? _objectiveTimer;

  // --- Derived getters ---
  int get totalUnread =>
      unreadCounts.values.fold(0, (sum, v) => sum + v);

  bool get isIntroComplete =>
      completedNodes.contains('talk_later_ok') ||
      completedNodes.contains('talk_later_why');

  /// Minutes remaining until Chapter 1 auto-triggers (10:10 PM). 0 if passed.
  int get minutesUntilChapter1 {
    final target = DateTime(2023, 10, 31, 22, 10);
    final diff = target.difference(gameTime).inMinutes;
    return diff > 0 ? diff : 0;
  }

  String formatClock(DateTime d) => DateFormat('h:mm a').format(d);

  /// 'yyyy-MM-dd' for a message's in-world day — drives the chat's
  /// "Today" / "Yesterday" date separators.
  String _dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  // --- Startup flow ---
  void completeWarning() {
    gamePhase = GamePhase.cinematic;
    notifyListeners();
  }

  Future<void> completeIntro() async {
    // Always land on the menu so the player picks New Game or Continue.
    gamePhase = GamePhase.start;
    notifyListeners();
  }

  /// New Game: power on the phone. No save slot is created yet — the first
  /// checkpoint() reached during play creates it.
  Future<void> newGame() async {
    activeSaveId = null;
    gamePhase = GamePhase.booting;
    notifyListeners();
  }

  /// Continue: resume an existing save slot exactly where it left off.
  Future<void> continueGame(String id) async {
    activeSaveId = id;
    await loadGame();
  }

  void completeBoot() {
    gamePhase = GamePhase.playing;
    _startClock();
    _beginNewGameIntro();
  }

  // --- Redesigned opening flow ---

  /// Fresh phone: empty contacts, 5 seconds of calm, then the first objective.
  void _beginNewGameIntro() {
    conversations = {};
    unreadCounts = {};
    addedContacts = [];
    selectedContactId = 'mark';
    phoneView = PhoneView.home;
    onboardingStep = OnboardingStep.intro;
    appsUnlocked = false;
    charismaPoints = 0;
    intuitionPoints = 0;
    _intuitionStarts.clear();
    _ch1Finished = false;
    hasChapter1Started = false;
    currentNodeId = 'D1_N1';
    completedNodes = {};
    currentChoices = [];
    _clearObjective();
    notifyListeners();

    _introTimer?.cancel();
    _introTimer =
        Timer(const Duration(seconds: 5), _beginAddContactObjective);
  }

  void _beginAddContactObjective() {
    onboardingStep = OnboardingStep.addContact;
    _setObjective(
      'Add Mark to your contacts',
      detail: 'Enter $markNumberFormatted in the Phone app',
    );
  }

  /// Called by the keypad when the player tries to save a dialed number.
  /// Returns true if it was Mark's number (and the contact was created).
  bool tryAddNumber(String digits) {
    if (digits != markNumberDigits) return false;
    addMarkContact();
    return true;
  }

  void addMarkContact() {
    if (!addedContacts.contains('mark')) {
      addedContacts = [...addedContacts, 'mark'];
    }
    conversations['mark'] = conversations['mark'] ?? [];

    onboardingStep = OnboardingStep.done;
    selectedContactId = 'mark';
    phoneView = PhoneView.chat;
    unreadCounts['mark'] = 0;

    // Chapter 1 proper begins: a Day 1 title card, then Ethan's opening lines
    // to Mark are handed to the player as choice boxes (node D1_N1).
    hasChapter1Started = true;
    _clearObjective();
    _showChapterTitle('DAY 1', '"new number who dis"');
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      showChapterTitle = false;
      _goToNode('D1_N1');
    });
  }

  // --- Objective banner ---
  void _setObjective(String title, {String? detail}) {
    objectiveTitle = title;
    objectiveDetail = detail;
    objectiveExpanded = true;
    notifyListeners();
    _armObjectiveCollapse();
  }

  void _clearObjective() {
    _objectiveTimer?.cancel();
    objectiveTitle = null;
    objectiveDetail = null;
    objectiveExpanded = false;
  }

  /// After 5s, the banner retracts into its circle.
  void _armObjectiveCollapse() {
    _objectiveTimer?.cancel();
    _objectiveTimer = Timer(const Duration(seconds: 5), () {
      objectiveExpanded = false;
      notifyListeners();
    });
  }

  /// Tapping the circle re-expands (and re-arms the auto-collapse).
  void toggleObjective() {
    if (!hasObjective) return;
    objectiveExpanded = !objectiveExpanded;
    notifyListeners();
    if (objectiveExpanded) {
      _armObjectiveCollapse();
    } else {
      _objectiveTimer?.cancel();
    }
  }

  void exitToMenu() {
    gamePhase = GamePhase.start;
    _stopClock();
    notifyListeners();
  }

  void requestExit() {
    gamePhase = GamePhase.exit;
    _stopClock();
    notifyListeners();
  }

  // --- Clock ---
  void _startClock() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (gamePhase != GamePhase.playing || showPauseMenu) return;
      gameTime = gameTime.add(const Duration(minutes: 1));
      // Legacy chapter auto-trigger is disabled while the story is redesigned.
      notifyListeners();
    });
  }

  void _stopClock() {
    _clockTimer?.cancel();
    _clockTimer = null;
  }

  // --- Navigation ---
  void openApp(String appId) {
    if (appId == 'messages') {
      phoneView = PhoneView.messagesList;
    } else if (appId == 'browser') {
      phoneView = PhoneView.browser;
    } else if (appId == 'phone') {
      phoneView = PhoneView.phone;
    } else if (appId == 'gallery') {
      phoneView = PhoneView.gallery;
    } else if (appId == 'notes') {
      phoneView = PhoneView.notes;
    } else if (appId == 'calendar') {
      phoneView = PhoneView.calendar;
    } else if (appId == 'mail') {
      phoneView = PhoneView.mail;
    } else if (appId == 'settings') {
      phoneView = PhoneView.settings;
    } else if (appId == 'files') {
      phoneView = PhoneView.files;
    }
    notifyListeners();
  }

  void selectContact(String contactId) {
    selectedContactId = contactId;
    phoneView = PhoneView.chat;
    unreadCounts[contactId] = 0;
    notifyListeners();
    _maybeReleaseChatGate();
  }

  void setPhoneView(PhoneView view) {
    phoneView = view;
    notifyListeners();
  }

  void goHome() {
    phoneView = PhoneView.home;
    notifyListeners();
  }

  // --- Pause menu ---
  void togglePause() {
    if (gamePhase != GamePhase.playing) return;
    showPauseMenu = !showPauseMenu;
    notifyListeners();
  }

  void resume() {
    showPauseMenu = false;
    notifyListeners();
  }

  // --- Story engine ---
  void _goToNode(String nodeId) {
    currentNodeId = nodeId;

    // Some beats wait for the player to open the right chat themselves instead
    // of the visible thread auto-switching. Park here until they do.
    final gate = _chatGates[nodeId];
    if (gate != null &&
        !(phoneView == PhoneView.chat && selectedContactId == gate[0])) {
      awaitingChatContactId = gate[0];
      _setObjective(gate[1], detail: gate[2]);
      notifyListeners();
      return;
    }

    notifyListeners();
    _processCurrentNode();
  }

  /// If the story is parked waiting for a chat to open and the player just
  /// opened it, release the gate and play the parked node.
  void _maybeReleaseChatGate() {
    if (awaitingChatContactId == null) return;
    if (selectedContactId == awaitingChatContactId &&
        phoneView == PhoneView.chat) {
      awaitingChatContactId = null;
      _clearObjective();
      _processCurrentNode();
    }
  }

  Future<void> _delay(int ms) =>
      Future.delayed(Duration(milliseconds: ms));

  Future<void> _processCurrentNode() async {
    final nodeId = currentNodeId;
    final node = fullStory[nodeId];

    // BUG FIX #4: never silently freeze on a missing node.
    if (node == null) {
      debugPrint('STORY ERROR: missing node "$nodeId"');
      return;
    }

    if (completedNodes.contains(nodeId)) {
      // Already played — just restore its choices if needed.
      if (!isTyping && currentChoices.isEmpty && node.choices.isNotEmpty) {
        currentChoices = _isAutoContinue(node.choices) ? [] : node.choices;
        notifyListeners();
      }
      return;
    }

    if (_processing) return;
    _processing = true;

    final contactId = node.contactId ?? 'sally';

    // BUG FIX #2: keep the visible chat in sync with the active speaker.
    if (contactId != selectedContactId) {
      selectedContactId = contactId;
      if (phoneView == PhoneView.chat) {
        unreadCounts[contactId] = 0;
      }
      notifyListeners();
      await _delay(400);
    }

    var loopMs = gameTime.millisecondsSinceEpoch;

    for (var i = 0; i < node.text.length; i++) {
      final text = node.text[i];

      final preDelay = 600 + _random.nextInt(500);
      await _delay(preDelay);
      loopMs += preDelay;

      isTyping = true;
      notifyListeners();

      final typingDuration =
          800 + (text.length * 40) + _random.nextInt(500);
      await _delay(typingDuration);
      loopMs += typingDuration;

      isTyping = false;
      gameTime = DateTime.fromMillisecondsSinceEpoch(loopMs);

      conversations[contactId] = [
        ...?conversations[contactId],
        Message(
          id: '${DateTime.now().microsecondsSinceEpoch}_$i',
          sender: 'other',
          text: text,
          timestamp: formatClock(gameTime),
          day: _dayKey(gameTime),
        ),
      ];

      _audio.playReceive();

      final viewing = phoneView == PhoneView.chat &&
          selectedContactId == contactId;
      if (!viewing) {
        unreadCounts[contactId] = (unreadCounts[contactId] ?? 0) + 1;
        lastIncomingContactId = contactId;
        incomingTick++;
      }

      notifyListeners();

      if (i < node.text.length - 1) {
        final postDelay = 400 + _random.nextInt(300);
        await _delay(postDelay);
        loopMs += postDelay;
      }
    }

    completedNodes = {...completedNodes, nodeId};
    _processing = false;

    // Decide: auto-advance bridge, or present choices.
    if (_isAutoContinue(node.choices)) {
      await _delay(700);
      _goToNode(node.choices.first.nextId);
    } else {
      currentChoices = node.choices;
      notifyListeners();
    }

    _checkChapterTransitions();
    _maybeSaveChapterStart();
    _handleNodeEffects(nodeId);
  }

  // --- Chapter 1 scripted side-effects ---
  //
  // Fired once, right after a node finishes typing. Keeps the engine itself
  // data-driven while letting specific story beats trigger contacts, day
  // transitions, the passcode mission, and the closing fade.
  void _handleNodeEffects(String nodeId) {
    switch (nodeId) {
      case 'D2_N3':
        // Mark "found her number in four minutes" — Sally is saved as a
        // contact so her thread can be opened.
        _addSallyContact();
        break;
      case 'D1_END':
        _beginDay2Transition();
        break;
      case 'D2_N12_MISSION':
        _beginPasscodeMission();
        break;
      case 'D2_END':
        _finishChapter1();
        break;
    }
  }

  void _addSallyContact() {
    if (!addedContacts.contains('sally')) {
      addedContacts = [...addedContacts, 'sally'];
    }
    conversations['sally'] = conversations['sally'] ?? [];
    notifyListeners();
  }

  /// Day 1 closes — a brief "Day 2" card, then Mark opens the morning thread.
  void _beginDay2Transition() {
    Future.delayed(const Duration(seconds: 2), () {
      _showChapterTitle('DAY 2', '"slide into her dms"');
      Future.delayed(const Duration(seconds: 3), () {
        showChapterTitle = false;
        gameTime = DateTime(2023, 11, 1, 9, 14);
        notifyListeners();
        _goToNode('D2_N1');
      });
    });
  }

  /// The first timed investigation: find the leaked passcode and unlock the
  /// phone. The intuition clock starts now; it resolves at the lock screen.
  void _beginPasscodeMission() {
    // If the player already cracked the code earlier (apps unlocked before the
    // mission even started), skip straight to the payoff so we never soft-lock.
    if (appsUnlocked) {
      _goToNode('D2_N14');
      return;
    }
    startIntuitionTask('find_passcode');
    _setObjective(
      'Find the passcode and unlock the phone',
      detail: 'Check the device details in Settings, then search the Browser.',
    );
  }

  /// Day 2 / Chapter 1 close — clean fade, no jump into unwritten content.
  void _finishChapter1() {
    if (_ch1Finished) return;
    _ch1Finished = true;
    checkpoint();
    Future.delayed(const Duration(seconds: 2), () {
      _showChapterTitle('CHAPTER 2', 'coming soon');
      notifyListeners();
    });
  }

  bool _isAutoContinue(List<Choice> choices) =>
      choices.length == 1 &&
      (choices.first.text == 'Continue' || choices.first.text == '...');

  void handleChoice(Choice choice) {
    // System "Continue"/"..." — advance with no player message.
    if (choice.text == 'Continue' || choice.text == '...') {
      currentChoices = [];
      _goToNode(choice.nextId);
      return;
    }

    final node = fullStory[currentNodeId];
    final contactId = node?.contactId ?? 'sally';

    final typingSeconds = 2 + (choice.text.length * 0.1);
    gameTime = gameTime.add(
        Duration(milliseconds: (typingSeconds * 1000).round()));

    conversations[contactId] = [
      ...?conversations[contactId],
      Message(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        sender: 'me',
        text: choice.text,
        timestamp: formatClock(gameTime),
        day: _dayKey(gameTime),
      ),
    ];

    _audio.playSend();
    if (choice.charisma) awardCharisma();
    currentChoices = [];
    _goToNode(choice.nextId);
  }

  // --- Chapter transitions ---
  void _checkChapter1Trigger() {
    final target = DateTime(2023, 10, 31, 22, 10);
    if (!hasChapter1Started &&
        !_transitioning1 &&
        !gameTime.isBefore(target)) {
      _transitioning1 = true;
      _showChapterTitle('CHAPTER 1', '"after 10"');

      Future.delayed(const Duration(seconds: 4), () {
        showChapterTitle = false;
        hasChapter1Started = true;
        _goToNode('c1_start');

        final viewingSally =
            phoneView == PhoneView.chat && selectedContactId == 'sally';
        if (!viewingSally) {
          selectedContactId = 'sally';
          unreadCounts['sally'] = (unreadCounts['sally'] ?? 0) + 1;
          lastIncomingContactId = 'sally';
          incomingTick++;
          _audio.playReceive();
        }
        notifyListeners();
      });
    }
  }

  void _checkChapterTransitions() {
    // Chapter 2: after Chapter 1's ending lines.
    const ch1EndNodes = ['c1_off_why', 'c1_off_mean', 'c1_off_now'];
    if (!hasChapter2Started &&
        !_transitioning2 &&
        ch1EndNodes.contains(currentNodeId) &&
        completedNodes.contains(currentNodeId)) {
      _transitioning2 = true;
      Future.delayed(const Duration(seconds: 2), () {
        timeSkipTarget = TimeSkipTarget.morning;
        showTimeSkip = true;
        notifyListeners();
      });
    }

    // Chapter 3: after Chapter 2 finishes.
    // BUG FIX #6: also require the node to be completed, matching Chapter 2.
    if (!hasChapter3Started &&
        !_transitioning3 &&
        currentNodeId == 'c2_finish' &&
        completedNodes.contains('c2_finish')) {
      _transitioning3 = true;
      Future.delayed(const Duration(seconds: 2), () {
        timeSkipTarget = TimeSkipTarget.evening;
        showTimeSkip = true;
        notifyListeners();
      });
    }

    // End of Chapter 3 — final auto-save.
    if (currentNodeId == 'c3_end_offline' &&
        completedNodes.contains('c3_end_offline') &&
        !_savedCh3End) {
      _savedCh3End = true;
      checkpoint();
    }
  }

  void handleTimeSkip() {
    showTimeSkip = false;
    if (timeSkipTarget == TimeSkipTarget.morning) {
      _showChapterTitle('CHAPTER 2', '"good morning"');
      Future.delayed(const Duration(seconds: 4), () {
        showChapterTitle = false;
        gameTime = DateTime(2023, 11, 1, 9, 0);
        hasChapter2Started = true;
        selectedContactId = 'sally';
        unreadCounts['sally'] = (unreadCounts['sally'] ?? 0) + 1;
        lastIncomingContactId = 'sally';
        incomingTick++;
        _audio.playReceive();
        _goToNode('c2_start');
        notifyListeners();
      });
    } else {
      _showChapterTitle('CHAPTER 3', '"did you hear about the park"');
      Future.delayed(const Duration(seconds: 4), () {
        showChapterTitle = false;
        gameTime = DateTime(2023, 11, 1, 17, 0);
        hasChapter3Started = true;
        selectedContactId = 'sally';
        unreadCounts['sally'] = (unreadCounts['sally'] ?? 0) + 1;
        lastIncomingContactId = 'sally';
        incomingTick++;
        _audio.playReceive();
        _goToNode('c3_start');
        notifyListeners();
      });
    }
  }

  void _showChapterTitle(String title, String subtitle) {
    chapterTitle = title;
    chapterSubtitle = subtitle;
    showChapterTitle = true;
    notifyListeners();
  }

  /// Fast-forward the prologue clock straight to the Chapter 1 trigger time.
  void skipToChapter1() {
    gameTime = DateTime(2023, 10, 31, 22, 10);
    _checkChapter1Trigger();
    notifyListeners();
  }

  // --- Chapter select (pause menu) ---
  void selectChapter(int chapter) {
    showPauseMenu = false;
    gamePhase = GamePhase.playing;

    // BUG FIX #3: reset every transition/save guard so future chapters
    // can still trigger after jumping around.
    _transitioning1 = false;
    _transitioning2 = false;
    _transitioning3 = false;
    _savedCh1 = false;
    _savedCh2 = false;
    _savedCh3 = false;
    _savedCh3End = false;
    _ch1Finished = false;
    _processing = false;

    conversations = initialConversations();
    unreadCounts = {'sally': 0, 'mom': 0, 'mark': 0, 'pizza': 0};
    addedContacts = [...contactOrder];
    onboardingStep = OnboardingStep.done;
    _clearObjective();
    completedNodes = {};
    currentChoices = [];
    isTyping = false;
    selectedContactId = 'sally';
    phoneView = PhoneView.chat;

    if (chapter == 1) {
      gameTime = DateTime(2023, 10, 31, 22, 10);
      hasChapter1Started = true;
      hasChapter2Started = false;
      hasChapter3Started = false;
      _transitioning1 = true; // already past the prologue
      currentNodeId = 'c1_start';
      _showChapterTitle('CHAPTER 1', '"after 10"');
    } else if (chapter == 2) {
      gameTime = DateTime(2023, 11, 1, 9, 0);
      hasChapter1Started = true;
      hasChapter2Started = true;
      hasChapter3Started = false;
      _transitioning1 = true;
      _transitioning2 = true;
      currentNodeId = 'c2_start';
      _showChapterTitle('CHAPTER 2', '"good morning"');
    } else {
      gameTime = DateTime(2023, 11, 1, 17, 0);
      hasChapter1Started = true;
      hasChapter2Started = true;
      hasChapter3Started = true;
      _transitioning1 = true;
      _transitioning2 = true;
      _transitioning3 = true;
      currentNodeId = 'c3_start';
      _showChapterTitle('CHAPTER 3', '"did you hear about the park"');
    }

    _startClock();
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      showChapterTitle = false;
      notifyListeners();
      _processCurrentNode();
    });
  }

  // --- Save / Load ---
  void _maybeSaveChapterStart() {
    if (hasChapter1Started && !_savedCh1) {
      _savedCh1 = true;
      checkpoint();
    }
    if (hasChapter2Started && !_savedCh2) {
      _savedCh2 = true;
      checkpoint();
    }
    if (hasChapter3Started && !_savedCh3) {
      _savedCh3 = true;
      checkpoint();
    }
  }

  /// A short progress label shown on the Continue list.
  String _progressLabel() {
    if (hasChapter3Started) return 'Chapter 3';
    if (hasChapter2Started) return 'Chapter 2';
    if (hasChapter1Started) return 'Chapter 1';
    switch (onboardingStep) {
      case OnboardingStep.firstMessage:
        return 'Texting Mark';
      case OnboardingStep.done:
        return 'Prologue';
      case OnboardingStep.addContact:
      case OnboardingStep.intro:
        return 'New phone';
      case OnboardingStep.none:
        return 'New game';
    }
  }

  /// Manually-placed save point. Writes the full game state into the active
  /// slot (creating the slot on the first checkpoint of a New Game).
  Future<void> checkpoint() async {
    isSaving = true;
    notifyListeners();

    if (activeSaveId == null) {
      final n = await SaveService.instance.count();
      activeSaveId =
          await SaveService.instance.createSave(name: 'Save ${n + 1}');
    }

    final state = {
      'gameTime': gameTime.toIso8601String(),
      'conversations': conversations.map(
        (k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()),
      ),
      'unreadCounts': unreadCounts,
      'addedContacts': addedContacts,
      'currentNodeId': currentNodeId,
      'completedNodes': completedNodes.toList(),
      'hasChapter1Started': hasChapter1Started,
      'hasChapter2Started': hasChapter2Started,
      'hasChapter3Started': hasChapter3Started,
      'selectedContactId': selectedContactId,
      'phoneView': phoneView.name,
      'onboardingStep': onboardingStep.name,
      'appsUnlocked': appsUnlocked,
      'charismaPoints': charismaPoints,
      'intuitionPoints': intuitionPoints,
    };
    await SaveService.instance
        .writeState(activeSaveId!, state, label: _progressLabel());

    Future.delayed(const Duration(seconds: 3), () {
      isSaving = false;
      notifyListeners();
    });
  }

  /// Restores [activeSaveId] (set by continueGame / newGame) into play.
  Future<void> loadGame() async {
    final id = activeSaveId;
    if (id == null) return;

    final data = await SaveService.instance.loadState(id);

    // Empty slot (created but never autosaved) — start the opening fresh.
    if (data == null || data.isEmpty) {
      gamePhase = GamePhase.playing;
      _startClock();
      _beginNewGameIntro();
      return;
    }

    try {
      gameTime = DateTime.parse(data['gameTime'] as String);

      final convRaw = data['conversations'] as Map<String, dynamic>;
      conversations = convRaw.map((k, v) => MapEntry(
            k,
            (v as List)
                .map((m) => Message.fromJson(m as Map<String, dynamic>))
                .toList(),
          ));

      unreadCounts = (data['unreadCounts'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v as int));

      addedContacts =
          (data['addedContacts'] as List?)?.map((e) => e as String).toList() ??
              [...contactOrder];

      currentNodeId = data['currentNodeId'] as String? ?? 'start';
      completedNodes =
          (data['completedNodes'] as List?)?.map((e) => e as String).toSet() ??
              {};
      hasChapter1Started = data['hasChapter1Started'] as bool? ?? false;
      hasChapter2Started = data['hasChapter2Started'] as bool? ?? false;
      hasChapter3Started = data['hasChapter3Started'] as bool? ?? false;
      selectedContactId = data['selectedContactId'] as String? ?? 'sally';
      phoneView = PhoneView.values.firstWhere(
        (e) => e.name == (data['phoneView'] as String? ?? 'home'),
        orElse: () => PhoneView.home,
      );
      onboardingStep = OnboardingStep.values.firstWhere(
        (e) => e.name == (data['onboardingStep'] as String? ?? 'done'),
        orElse: () => OnboardingStep.done,
      );
      appsUnlocked = data['appsUnlocked'] as bool? ?? false;
      charismaPoints = data['charismaPoints'] as int? ?? 0;
      intuitionPoints = data['intuitionPoints'] as int? ?? 0;
      _intuitionStarts.clear();

      // Restore guards consistent with progress so we don't replay transitions.
      _transitioning1 = hasChapter1Started;
      _transitioning2 = hasChapter2Started;
      _transitioning3 = hasChapter3Started;
      _savedCh1 = hasChapter1Started;
      _savedCh2 = hasChapter2Started;
      _savedCh3 = hasChapter3Started;
      _savedCh3End = currentNodeId == 'c3_end_offline';
      _ch1Finished = completedNodes.contains('D2_END');
      _processing = false;
      isTyping = false;

      // Restore the active node's choices (legacy story).
      final node = fullStory[currentNodeId];
      if (node != null && completedNodes.contains(currentNodeId)) {
        currentChoices = _isAutoContinue(node.choices) ? [] : node.choices;
      } else {
        currentChoices = [];
      }

      // Re-establish the objective HUD from the restored onboarding step.
      _restoreObjective();

      // Resuming mid-passcode-mission: re-arm the intuition clock and objective
      // so the player can still finish (the speed bonus restarts from load).
      if (currentNodeId == 'D2_N12_MISSION' && !appsUnlocked) {
        startIntuitionTask('find_passcode');
        _setObjective(
          'Find the passcode and unlock the phone',
          detail:
              'Check the device details in Settings, then search the Browser.',
        );
      }

      // Resuming on a parked chat-gate node: re-arm the "open the chat"
      // objective so the player can still release it.
      final gate = _chatGates[currentNodeId];
      if (gate != null && !completedNodes.contains(currentNodeId)) {
        awaitingChatContactId = gate[0];
        _setObjective(gate[1], detail: gate[2]);
      }

      gamePhase = GamePhase.playing;
      showPauseMenu = false;
      _startClock();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load save: $e');
    }
  }

  /// Rebuilds the objective banner after loading, based on where the
  /// onboarding left off.
  void _restoreObjective() {
    switch (onboardingStep) {
      case OnboardingStep.intro:
      case OnboardingStep.addContact:
        onboardingStep = OnboardingStep.addContact;
        _setObjective(
          'Add Mark to your contacts',
          detail: 'Enter $markNumberFormatted in the Phone app',
        );
        break;
      case OnboardingStep.firstMessage:
        _setObjective(
          'Text Mark from your new phone',
          detail: 'Let him know you got a new number',
        );
        break;
      case OnboardingStep.done:
      case OnboardingStep.none:
        _clearObjective();
    }
  }

  Future<void> renameSave(String id, String name) =>
      SaveService.instance.rename(id, name.trim().isEmpty ? 'Save' : name.trim());

  Future<void> deleteSave(String id) => SaveService.instance.delete(id);

  /// Restart: erase the current save entirely and replay from the opening.
  /// No new save exists until the next checkpoint is reached again.
  Future<void> restartGame() async {
    if (activeSaveId != null) {
      await SaveService.instance.delete(activeSaveId!);
      activeSaveId = null;
    }

    gameTime = DateTime(2023, 10, 31, 21, 0);
    conversations = initialConversations();
    unreadCounts = {'sally': 1, 'mom': 0, 'mark': 0, 'pizza': 0};
    currentNodeId = 'start';
    completedNodes = {};
    currentChoices = [];
    isTyping = false;
    _processing = false;
    hasChapter1Started = false;
    hasChapter2Started = false;
    hasChapter3Started = false;
    _transitioning1 = false;
    _transitioning2 = false;
    _transitioning3 = false;
    _savedCh1 = false;
    _savedCh2 = false;
    _savedCh3 = false;
    _savedCh3End = false;
    _ch1Finished = false;
    selectedContactId = 'sally';
    phoneView = PhoneView.home;
    showPauseMenu = false;
    showChapterTitle = false;
    showTimeSkip = false;

    gamePhase = GamePhase.playing;
    _startClock();
    _beginNewGameIntro();
  }

  @override
  void dispose() {
    _stopClock();
    _introTimer?.cancel();
    _objectiveTimer?.cancel();
    super.dispose();
  }
}
