import '../models/story_node.dart';
import '../models/choice.dart';

Choice _cont(String nextId) => Choice(text: 'Continue', nextId: nextId);

final Map<String, StoryNode> chapter2 = {
  // --- CHAPTER 2 START: 9:00 AM ---
  'c2_start': StoryNode(
    id: 'c2_start',
    text: const [], // Ethan starts
    choices: const [
      Choice(text: 'hey good morning', nextId: 'c2_sally_morning'),
    ],
  ),
  'c2_sally_morning': StoryNode(
    id: 'c2_sally_morning',
    text: const ['morning'],
    choices: const [
      Choice(text: 'sleep okay?', nextId: 'c2_sleep'),
      Choice(text: "you're up early", nextId: 'c2_early'),
      Choice(text: "how's the homework situation lol", nextId: 'c2_homework'),
    ],
  ),
  'c2_sleep': StoryNode(
    id: 'c2_sleep',
    text: const ['yeah'],
    choices: [_cont('c2_day_check')],
  ),
  'c2_early': StoryNode(
    id: 'c2_early',
    text: const ['not really'],
    choices: [_cont('c2_day_check')],
  ),
  'c2_homework': StoryNode(
    id: 'c2_homework',
    text: const ['done'],
    choices: [_cont('c2_day_check')],
  ),
  'c2_day_check': StoryNode(
    id: 'c2_day_check',
    choices: const [
      Choice(text: 'nice day out today btw', nextId: 'c2_nice_day'),
      Choice(text: 'i walked past the old park this morning actually', nextId: 'c2_park_morning'),
      Choice(text: 'you doing anything today', nextId: 'c2_doing_today'),
    ],
  ),
  'c2_nice_day': StoryNode(
    id: 'c2_nice_day',
    text: const ['is it', 'maybe'],
    choices: [_cont('c2_okay_check')],
  ),
  'c2_park_morning': StoryNode(
    id: 'c2_park_morning',
    text: const ['okay', '👍'],
    choices: [_cont('c2_okay_check')],
  ),
  'c2_doing_today': StoryNode(
    id: 'c2_doing_today',
    text: const ['not sure', 'oh'],
    choices: [_cont('c2_okay_check')],
  ),
  'c2_okay_check': StoryNode(
    id: 'c2_okay_check',
    choices: const [
      Choice(text: 'you seem a little quiet', nextId: 'c2_quiet'),
      Choice(text: 'did i say something weird', nextId: 'c2_weird'),
      Choice(text: 'nvm forget i asked', nextId: 'c2_nvm'),
    ],
  ),
  'c2_quiet': StoryNode(
    id: 'c2_quiet',
    text: const ["i'm fine. just tired"],
    choices: [_cont('c2_apology')],
  ),
  'c2_weird': StoryNode(
    id: 'c2_weird',
    text: const ['no. why'],
    choices: [_cont('c2_apology')],
  ),
  'c2_nvm': StoryNode(
    id: 'c2_nvm',
    text: const ["i'm fine ethan"],
    choices: [_cont('c2_apology')],
  ),
  'c2_apology': StoryNode(
    id: 'c2_apology',
    text: const ["you don't have to apologize"],
    choices: const [
      Choice(text: 'okay 👍', nextId: 'c2_okay_thumb'),
      Choice(text: 'just feels different from last night i guess', nextId: 'c2_different'),
      Choice(text: "you sure you're good", nextId: 'c2_sure_good'),
    ],
  ),
  'c2_okay_thumb': StoryNode(
    id: 'c2_okay_thumb',
    text: const ['i have to go do something', "i'll message you later"],
    choices: [_cont('c2_mom_start')],
  ),
  'c2_different': StoryNode(
    id: 'c2_different',
    text: const ['what do you mean'],
    choices: const [
      Choice(text: 'nothing. nevermind', nextId: 'c2_diff_nvm'),
      Choice(text: "we were talking about a lot. and now it's just. idk", nextId: 'c2_diff_lot'),
    ],
  ),
  'c2_diff_nvm': StoryNode(
    id: 'c2_diff_nvm',
    text: const ['okay', 'i have to go do something', "i'll message you later"],
    choices: [_cont('c2_mom_start')],
  ),
  'c2_diff_lot': StoryNode(
    id: 'c2_diff_lot',
    text: const ['i remember. i just have a lot on my mind', 'i have to go do something', "i'll message you later"],
    choices: [_cont('c2_mom_start')],
  ),
  'c2_sure_good': StoryNode(
    id: 'c2_sure_good',
    text: const ["yes. i'm sure", 'i have to go do something', "i'll message you later"],
    choices: [_cont('c2_mom_start')],
  ),

  // --- MOM SECTION ---
  'c2_mom_start': StoryNode(
    id: 'c2_mom_start',
    contactId: 'mom',
    text: const [
      'Ethan i just got an email from your school',
      'your grades are dropping. badly.',
      "i'm at work right now so i can't call but we are talking about this tonight",
    ],
    choices: const [
      Choice(text: "it's not that bad", nextId: 'c2_mom_bad'),
      Choice(text: "i know. i'll fix it", nextId: 'c2_mom_fix'),
      Choice(text: 'okay', nextId: 'c2_mom_okay'),
    ],
  ),
  'c2_mom_bad': StoryNode(
    id: 'c2_mom_bad',
    contactId: 'mom',
    text: const [
      'Ethan your math is a D. your english is barely passing. how is that not bad',
      "i don't understand what is going on with you lately",
    ],
    choices: [_cont('c2_mom_health')],
  ),
  'c2_mom_fix': StoryNode(
    id: 'c2_mom_fix',
    contactId: 'mom',
    text: const [
      'you said that last month',
      'i need you to actually do something about it not just say it',
    ],
    choices: [_cont('c2_mom_health')],
  ),
  'c2_mom_okay': StoryNode(
    id: 'c2_mom_okay',
    contactId: 'mom',
    text: const [
      "that's all you have to say? okay?",
      "ethan i'm worried about you. you barely talk to me anymore",
    ],
    choices: [_cont('c2_mom_health')],
  ),
  'c2_mom_health': StoryNode(
    id: 'c2_mom_health',
    contactId: 'mom',
    text: const ['are you sleeping properly? eating?'],
    choices: const [
      Choice(text: "yes mom i'm fine", nextId: 'c2_mom_fine'),
      Choice(text: "i've just been distracted lately", nextId: 'c2_mom_distracted'),
      Choice(text: 'can we talk tonight i\'m kind of busy rn', nextId: 'c2_mom_busy'),
    ],
  ),
  'c2_mom_fine': StoryNode(
    id: 'c2_mom_fine',
    contactId: 'mom',
    text: const [
      "you don't seem fine",
      "i'll be home by 7. please be there.",
    ],
    choices: [_cont('c2_mom_end')],
  ),
  'c2_mom_distracted': StoryNode(
    id: 'c2_mom_distracted',
    contactId: 'mom',
    text: const ['distracted by what'],
    choices: const [
      Choice(text: 'just stuff. school stress', nextId: 'c2_mom_stress'),
      Choice(text: "nothing. i'll handle it", nextId: 'c2_mom_handle'),
    ],
  ),
  'c2_mom_stress': StoryNode(
    id: 'c2_mom_stress',
    contactId: 'mom',
    text: const [
      'ethan "nothing" is not an answer',
      "i'll be home by 7. we're talking.",
    ],
    choices: [_cont('c2_mom_end')],
  ),
  'c2_mom_handle': StoryNode(
    id: 'c2_mom_handle',
    contactId: 'mom',
    text: const [
      'ethan "nothing" is not an answer',
      "i'll be home by 7. we're talking.",
    ],
    choices: [_cont('c2_mom_end')],
  ),
  'c2_mom_busy': StoryNode(
    id: 'c2_mom_busy',
    contactId: 'mom',
    text: const [
      'okay. but ethan',
      'i love you. i just need you to talk to me sometimes',
      'home by 7.',
    ],
    choices: [_cont('c2_mom_end')],
  ),
  'c2_mom_end': StoryNode(
    id: 'c2_mom_end',
    contactId: 'mom',
    text: const ['💙'],
    choices: [_cont('c2_sally_return')],
  ),

  // --- SALLY RETURN ---
  'c2_sally_return': StoryNode(
    id: 'c2_sally_return',
    text: const ["hey i'm back"],
    choices: const [
      Choice(text: 'hey. that was quick', nextId: 'c2_quick'),
      Choice(text: 'welcome back', nextId: 'c2_welcome'),
      Choice(text: 'hey', nextId: 'c2_hey_back'),
    ],
  ),
  'c2_quick': StoryNode(
    id: 'c2_quick',
    text: const [
      'sorry about earlier',
      "i'm not really a morning person",
    ],
    choices: [_cont('c2_morning_person')],
  ),
  'c2_welcome': StoryNode(
    id: 'c2_welcome',
    text: const [
      'sorry about earlier',
      "i'm not really a morning person",
    ],
    choices: [_cont('c2_morning_person')],
  ),
  'c2_hey_back': StoryNode(
    id: 'c2_hey_back',
    text: const [
      'sorry about earlier',
      "i'm not really a morning person",
    ],
    choices: [_cont('c2_morning_person')],
  ),
  'c2_morning_person': StoryNode(
    id: 'c2_morning_person',
    choices: const [
      Choice(text: "no you're good. i get it", nextId: 'c2_get_it'),
      Choice(text: 'yeah i noticed lol', nextId: 'c2_noticed'),
      Choice(text: "it's fine", nextId: 'c2_fine'),
    ],
  ),
  'c2_get_it': StoryNode(
    id: 'c2_get_it',
    text: const ['what are you doing today'],
    choices: [_cont('c2_doing_today_2')],
  ),
  'c2_noticed': StoryNode(
    id: 'c2_noticed',
    text: const [
      'was i that obvious',
      'sorry',
      'what are you doing today',
    ],
    choices: [_cont('c2_doing_today_2')],
  ),
  'c2_fine': StoryNode(
    id: 'c2_fine',
    text: const ['what are you doing today'],
    choices: [_cont('c2_doing_today_2')],
  ),
  'c2_doing_today_2': StoryNode(
    id: 'c2_doing_today_2',
    choices: const [
      Choice(text: 'nothing probably. just staying in', nextId: 'c2_staying_in'),
      Choice(text: 'might go outside later. clear my head', nextId: 'c2_outside'),
      Choice(text: 'honestly no idea. today feels weird already', nextId: 'c2_weird_day'),
    ],
  ),
  'c2_staying_in': StoryNode(
    id: 'c2_staying_in',
    text: const ['sally can i ask you something'],
    choices: [_cont('c2_ask_something')],
  ),
  'c2_outside': StoryNode(
    id: 'c2_outside',
    text: const [
      'where',
      'oh',
      'not the park though right',
    ],
    choices: const [
      Choice(text: 'lol why not the park', nextId: 'c2_park_why'),
      Choice(text: 'why do you say it like that', nextId: 'c2_park_tone'),
    ],
  ),
  'c2_weird_day': StoryNode(
    id: 'c2_weird_day',
    text: const ['weird how'],
    choices: const [
      Choice(text: 'idk. just one of those days', nextId: 'c2_weird_idk'),
      Choice(text: 'got some stuff going on at home. nothing major', nextId: 'c2_weird_home'),
    ],
  ),
  'c2_weird_idk': StoryNode(
    id: 'c2_weird_idk',
    text: const ['yeah', 'i know that feeling'],
    choices: [_cont('c2_ask_something')],
  ),
  'c2_weird_home': StoryNode(
    id: 'c2_weird_home',
    text: const ['yeah', 'i know that feeling'],
    choices: [_cont('c2_ask_something')],
  ),
  'c2_park_why': StoryNode(
    id: 'c2_park_why',
    text: const ['no reason', 'just. go somewhere nicer'],
    choices: [_cont('c2_ask_something')],
  ),
  'c2_park_tone': StoryNode(
    id: 'c2_park_tone',
    text: const ["i didn't say it like anything", "i just meant there's better places"],
    choices: [_cont('c2_ask_something')],
  ),
  'c2_ask_something': StoryNode(
    id: 'c2_ask_something',
    text: const ['yeah'],
    choices: const [
      Choice(text: 'have you ever actually been to that park', nextId: 'c2_ask_park'),
      Choice(text: "do you ever feel like you don't really know someone", nextId: 'c2_ask_know'),
      Choice(text: "nevermind. it's dumb", nextId: 'c2_ask_nvm'),
    ],
  ),
  'c2_ask_park': StoryNode(
    id: 'c2_ask_park',
    text: const [
      'which park',
      '...',
      'why do you keep bringing that up',
    ],
    choices: const [
      Choice(text: 'just curious. heard something about it', nextId: 'c2_park_curious'),
      Choice(text: 'someone mentioned it and it stuck in my head idk', nextId: 'c2_park_stuck'),
    ],
  ),
  'c2_park_curious': StoryNode(
    id: 'c2_park_curious',
    text: const ['ethan', 'just leave it alone okay', 'please'],
    choices: [_cont('c2_end_convo')],
  ),
  'c2_park_stuck': StoryNode(
    id: 'c2_park_stuck',
    text: const ['ethan', 'just leave it alone okay', 'please'],
    choices: [_cont('c2_end_convo')],
  ),
  'c2_ask_know': StoryNode(
    id: 'c2_ask_know',
    text: const [
      'what do you mean',
      '...',
      'yeah',
      'i think about that a lot actually',
      "doesn't matter",
      'just people',
    ],
    choices: [_cont('c2_end_convo')],
  ),
  'c2_ask_nvm': StoryNode(
    id: 'c2_ask_nvm',
    text: const ['tell me', 'okay'],
    choices: [_cont('c2_end_convo')],
  ),
  'c2_end_convo': StoryNode(
    id: 'c2_end_convo',
    text: const [
      'i should go eat something',
      'talk later?',
    ],
    choices: const [
      Choice(text: 'yeah. talk later', nextId: 'c2_end_bye'),
      Choice(text: 'hey sally', nextId: 'c2_end_hey'),
      Choice(text: 'sure', nextId: 'c2_end_bye'),
    ],
  ),
  'c2_end_bye': StoryNode(
    id: 'c2_end_bye',
    text: const ['later ethan 🙂'],
    choices: [_cont('c2_finish')],
  ),
  'c2_end_hey': StoryNode(
    id: 'c2_end_hey',
    text: const [
      'yeah?',
      '...',
      'yeah',
      'it was',
      'later ethan 🙂',
    ],
    choices: [_cont('c2_finish')],
  ),
  'c2_finish': StoryNode(
    id: 'c2_finish',
    text: const [],
    choices: const [], // End of chapter
  ),
};
