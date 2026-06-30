import '../models/story_node.dart';
import '../models/choice.dart';

// Helper for an auto-advancing bridge (no player line is shown).
Choice _cont(String nextId) => Choice(text: 'Continue', nextId: nextId);

/// Chapter 1 — "Messages from the Void" (script v2-7).
///
/// Day 1 is the Mark thread; Day 2 moves Mark -> Sally -> the timed passcode
/// mission -> back to Mark. Every Ethan line is a player choice (a tappable
/// box). A node's [text] holds only the *other* person's lines — the engine
/// renders Ethan's chosen line itself, so the script's `ETHAN: [sends: …]`
/// echoes are not duplicated here.
final Map<String, StoryNode> chapter1 = {
  // ===========================================================================
  // DAY 1 — "new number who dis"   (contact: mark)
  // ===========================================================================

  // Opening text to Mark — blank chat, player sends first.
  'D1_N1': StoryNode(
    id: 'D1_N1',
    contactId: 'mark',
    text: const [],
    choices: const [
      Choice(text: 'hey mark its me, new number', nextId: 'D1_N2'),
      Choice(text: "yo. new phone. don't ask", nextId: 'D1_N2'),
      Choice(text: 'guess who', nextId: 'D1_N2_C'),
    ],
  ),
  'D1_N2': StoryNode(
    id: 'D1_N2',
    contactId: 'mark',
    text: const [
      'who is this',
      'bro if this is jayden i swear to god',
    ],
    choices: const [
      Choice(text: "it's ethan man", nextId: 'D1_N3'),
      // Charisma: defusing Mark's panic with easy humour, not the obvious line.
      Choice(text: "it's not jayden lol", nextId: 'D1_N3', charisma: true),
    ],
  ),
  'D1_N2_C': StoryNode(
    id: 'D1_N2_C',
    contactId: 'mark',
    text: const [
      '...',
      "jayden i'm going to actually block you",
    ],
    choices: const [
      Choice(text: "it's ethan!! wrong person", nextId: 'D1_N3'),
      Choice(text: "okay it's ethan, sorry", nextId: 'D1_N3'),
    ],
  ),
  'D1_N3': StoryNode(
    id: 'D1_N3',
    contactId: 'mark',
    text: const [
      'oh',
      'what happened to your old one',
    ],
    choices: const [
      Choice(text: 'screen just died. completely black', nextId: 'D1_N4'),
      Choice(text: "long story. it's gone", nextId: 'D1_N4'),
    ],
  ),
  'D1_N4': StoryNode(
    id: 'D1_N4',
    contactId: 'mark',
    text: const ["so where'd you get this one so fast"],
    choices: const [
      Choice(text: 'found it on a bench lol', nextId: 'D1_N5_A'),
      Choice(text: 'found it near the park on route 9', nextId: 'D1_N5_B'),
      Choice(text: 'i bought it', nextId: 'D1_N5_LIE'),
      Choice(text: "it's complicated", nextId: 'D1_N5_C'),
    ],
  ),
  // The "I bought it" lie — Mark instantly catches it and Ethan gets busted.
  'D1_N5_LIE': StoryNode(
    id: 'D1_N5_LIE',
    contactId: 'mark',
    text: const [
      'bought it. with what money',
      "last week you couldn't even afford a lollipop",
      "you didn't buy anything lol. where'd you actually get it",
    ],
    choices: const [
      Choice(text: 'okay okay i found it', nextId: 'D1_N6'),
      Choice(text: 'fine. it was on a bench near route 9', nextId: 'D1_N6'),
    ],
  ),
  'D1_N5_A': StoryNode(
    id: 'D1_N5_A',
    contactId: 'mark',
    text: const ['you KEPT someone\'s phone'],
    choices: const [
      Choice(text: 'i waited like ten minutes', nextId: 'D1_N6'),
      Choice(text: 'nobody was around man', nextId: 'D1_N6'),
    ],
  ),
  'D1_N5_B': StoryNode(
    id: 'D1_N5_B',
    contactId: 'mark',
    text: const [
      'the abandoned one??',
      'who leaves a phone out there',
    ],
    choices: const [
      Choice(text: 'exactly. so finders keepers', nextId: 'D1_N6'),
      Choice(text: 'no idea. it was just sitting there', nextId: 'D1_N6'),
    ],
  ),
  'D1_N5_C': StoryNode(
    id: 'D1_N5_C',
    contactId: 'mark',
    text: const ['ethan'],
    choices: const [
      Choice(text: 'okay i found it on a bench near route 9', nextId: 'D1_N6'),
      Choice(text: 'i found it okay. near that old park', nextId: 'D1_N6'),
    ],
  ),
  'D1_N6': StoryNode(
    id: 'D1_N6',
    contactId: 'mark',
    text: const [
      'logic of an actual criminal',
      'does it at least work fine',
    ],
    choices: const [
      Choice(text: 'yeah works perfectly actually', nextId: 'D1_N8'),
      Choice(text: 'checking now', nextId: 'D1_N8'),
    ],
  ),
  'D1_N8': StoryNode(
    id: 'D1_N8',
    contactId: 'mark',
    text: const [
      'nice',
      'keep it. finders keepers',
    ],
    choices: const [
      Choice(text: 'exactly what i said', nextId: 'D1_N9'),
      Choice(text: "yeah i'm keeping it", nextId: 'D1_N9'),
    ],
  ),
  'D1_N9': StoryNode(
    id: 'D1_N9',
    contactId: 'mark',
    text: const [
      'look through it though. reset it after',
      "don't want someone tracking their lost phone to your house lol",
    ],
    choices: const [
      Choice(
          text: 'half the apps are locked. wants a passcode',
          nextId: 'D1_N10_LOCK'),
      Choice(
          text: "can't even get into most of it. wants a passcode",
          nextId: 'D1_N10_LOCK'),
    ],
  ),
  // Mark is a DEAD END on the locked apps — only Sally (Day 2) makes a mission
  // of it.
  'D1_N10_LOCK': StoryNode(
    id: 'D1_N10_LOCK',
    contactId: 'mark',
    text: const [
      "eh, don't even bother",
      "you're wiping it tonight anyway. whole thing resets",
    ],
    choices: const [
      Choice(text: 'yeah fair', nextId: 'D1_N11'),
      Choice(text: "guess you're right", nextId: 'D1_N11'),
    ],
  ),
  'D1_N11': StoryNode(
    id: 'D1_N11',
    contactId: 'mark',
    text: const ['look just reset it tonight. clean slate'],
    choices: const [
      Choice(text: 'yeah yeah. goodnight mark', nextId: 'D1_END'),
      Choice(text: 'okay. night', nextId: 'D1_END'),
    ],
  ),
  // End of Day 1 — provider catches this node and runs the day transition.
  'D1_END': StoryNode(
    id: 'D1_END',
    contactId: 'mark',
    text: const ['goodnight. seriously reset it'],
    choices: const [],
  ),

  // ===========================================================================
  // DAY 2 — "slide into her dms"   (mark first, then sally)
  // ===========================================================================

  'D2_N1': StoryNode(
    id: 'D2_N1',
    contactId: 'mark',
    text: const [
      'okay so',
      'computer class. you and the girl in the third row',
      'talk',
    ],
    choices: const [
      Choice(text: 'what girl', nextId: 'D2_N2_A'),
      Choice(
          text: "i don't know what you're talking about", nextId: 'D2_N2_B'),
      Choice(text: "she's just in my class man", nextId: 'D2_N2_C'),
    ],
  ),
  'D2_N2_A': StoryNode(
    id: 'D2_N2_A',
    contactId: 'mark',
    text: const [
      'bro you stared at her for the entire linked list lecture',
      "mr henderson asked you a question and you said 'sally'",
    ],
    choices: const [
      Choice(text: "i said 'valid'", nextId: 'D2_N3'),
      Choice(text: 'i was distracted okay', nextId: 'D2_N3'),
    ],
  ),
  'D2_N2_B': StoryNode(
    id: 'D2_N2_B',
    contactId: 'mark',
    text: const [
      'her name is sally. third row. you\'ve dropped your pen near her desk four times this semester',
    ],
    choices: const [
      Choice(text: 'the floor is uneven', nextId: 'D2_N3'),
      Choice(text: 'okay fine. what about her', nextId: 'D2_N3'),
    ],
  ),
  'D2_N2_C': StoryNode(
    id: 'D2_N2_C',
    contactId: 'mark',
    text: const [
      'you kept the mountain wallpaper from that found phone',
      'and she mentioned she likes hiking last week. coincidence?',
    ],
    choices: const [
      Choice(text: 'yes. that is a coincidence', nextId: 'D2_N3'),
      Choice(text: '...shut up', nextId: 'D2_N3'),
    ],
  ),
  // Provider catches D2_N3 completion to auto-save Sally Thorne as a contact.
  'D2_N3': StoryNode(
    id: 'D2_N3',
    contactId: 'mark',
    text: const [
      'okay look. i found her number in four minutes',
      "you're welcome",
    ],
    choices: const [
      Choice(
          text: "mark i'm not just texting her out of nowhere",
          nextId: 'D2_N4'),
      Choice(text: "bro you can't just do that", nextId: 'D2_N4'),
      Choice(text: '...okay fine', nextId: 'D2_N4_EASY'),
    ],
  ),
  'D2_N4': StoryNode(
    id: 'D2_N4',
    contactId: 'mark',
    text: const [
      "you literally have a new number. she doesn't know it's you yet",
      'perfect cover. just say hi',
    ],
    choices: const [
      Choice(
          text: "okay but if this is weird it's your fault", nextId: 'D2_N5'),
      Choice(text: 'fine. one message', nextId: 'D2_N5'),
    ],
  ),
  'D2_N4_EASY': StoryNode(
    id: 'D2_N4_EASY',
    contactId: 'mark',
    text: const ['i knew it'],
    choices: const [
      Choice(text: "don't make it weird", nextId: 'D2_N5'),
      Choice(text: 'just send me the number', nextId: 'D2_N5'),
    ],
  ),

  // --- Sally thread opens. Blank — player sends first. ---
  'D2_N5': StoryNode(
    id: 'D2_N5',
    contactId: 'sally',
    text: const [],
    choices: const [
      Choice(text: "hey, it's ethan. from computer class", nextId: 'D2_N6_A'),
      // Charisma: the cheeky cold-open, not the safe earnest intro.
      Choice(
          text: 'hey! random question but is this sally',
          nextId: 'D2_N6_B',
          charisma: true),
      Choice(text: 'hi', nextId: 'D2_N6_C'),
    ],
  ),
  'D2_N6_A': StoryNode(
    id: 'D2_N6_A',
    contactId: 'sally',
    text: const [
      'oh',
      'hey ethan from computer class',
      'new number?',
    ],
    choices: [_cont('D2_N7')],
  ),
  'D2_N6_B': StoryNode(
    id: 'D2_N6_B',
    contactId: 'sally',
    text: const ["...depends who's asking"],
    choices: const [
      Choice(text: "lol it's ethan. from computer class", nextId: 'D2_N7'),
      Choice(text: 'ethan! hi. mark gave me your number', nextId: 'D2_N7'),
    ],
  ),
  'D2_N6_C': StoryNode(
    id: 'D2_N6_C',
    contactId: 'sally',
    text: const [
      '...hi?',
      'who is this',
    ],
    choices: const [
      Choice(
          text: 'ethan. from computer class. sorry this is random',
          nextId: 'D2_N7'),
      Choice(
          text: "ethan lol. mark gave me your number, hope that's okay",
          nextId: 'D2_N7'),
    ],
  ),
  'D2_N7': StoryNode(
    id: 'D2_N7',
    contactId: 'sally',
    text: const [
      'mark. of course',
      'so is this a new number or',
    ],
    choices: const [
      Choice(
          text: 'yeah my old phone died. found a replacement',
          nextId: 'D2_N8'),
      Choice(
          text: 'new phone actually. my old one completely died',
          nextId: 'D2_N8'),
    ],
  ),
  'D2_N8': StoryNode(
    id: 'D2_N8',
    contactId: 'sally',
    text: const ['found?'],
    choices: const [
      Choice(
          text: 'yeah on a bench near the park on route 9',
          nextId: 'D2_N9_PARK'),
      Choice(
          text: 'found slash kept. it was on a bench, nobody around',
          nextId: 'D2_N9_VAGUE'),
    ],
  ),
  'D2_N9_PARK': StoryNode(
    id: 'D2_N9_PARK',
    contactId: 'sally',
    text: const ['the park'],
    choices: const [
      Choice(
          text: 'yeah the abandoned one. bench just outside the east fence',
          nextId: 'D2_N10'),
      Choice(
          text: 'yeah the closed one. weird place to lose a phone right',
          nextId: 'D2_N10'),
    ],
  ),
  'D2_N9_VAGUE': StoryNode(
    id: 'D2_N9_VAGUE',
    contactId: 'sally',
    text: const ['which area'],
    choices: const [
      Choice(text: 'route 9. near that old park', nextId: 'D2_N10'),
      Choice(text: 'like the east side of town', nextId: 'D2_N10'),
    ],
  ),
  'D2_N10': StoryNode(
    id: 'D2_N10',
    contactId: 'sally',
    text: const [
      "that's kind of random",
      'was there anything on it',
    ],
    choices: const [
      Choice(
          text: 'couldn\'t get far honestly. half the apps are locked',
          nextId: 'D2_N11_LOCKED'),
      Choice(
          text: "tried to but most of it won't open -- wants a passcode",
          nextId: 'D2_N11_LOCKED'),
      Choice(
          text: "not sure. most of it's locked behind a passcode",
          nextId: 'D2_N11_LOCKED'),
    ],
  ),
  'D2_N11_LOCKED': StoryNode(
    id: 'D2_N11_LOCKED',
    contactId: 'sally',
    text: const ['locked how'],
    choices: const [
      Choice(
          text:
              'photos, notes, files -- they all want a passcode i don\'t have',
          nextId: 'D2_N11b'),
      Choice(
          text: "passcode screen. it's not even my phone so i've got no clue",
          nextId: 'D2_N11b'),
    ],
  ),
  // Mission trigger.
  'D2_N11b': StoryNode(
    id: 'D2_N11b',
    contactId: 'sally',
    text: const [
      "nobody memorises a service code. it's written down somewhere",
      'try the browser. phones like that, the factory codes leak online',
      "find the passcode. then we'll actually see what's on it",
    ],
    choices: const [
      // Charisma: half-accuses her while teasing — a risk, not the "nice" line.
      Choice(
          text: 'you really know your way around a stranger\'s phone 👀',
          nextId: 'D2_N12_MISSION',
          charisma: true),
      Choice(text: 'on it. give me a sec', nextId: 'D2_N12_MISSION'),
      Choice(
          text: "isn't that a bit much for a found phone?",
          nextId: 'D2_N12_MISSION'),
    ],
  ),
  // The timed passcode mission. The provider starts the intuition timer and
  // the objective here, presents no choices, and resumes at D2_N14 once the
  // apps are unlocked at the lock screen.
  'D2_N12_MISSION': StoryNode(
    id: 'D2_N12_MISSION',
    contactId: 'sally',
    text: const [],
    choices: const [],
  ),

  // --- Back in the Sally thread, phone unlocked. ---
  'D2_N14': StoryNode(
    id: 'D2_N14',
    contactId: 'sally',
    text: const [],
    choices: const [
      Choice(text: "okay. i'm in. that code actually worked", nextId: 'D2_N15'),
      Choice(text: "got it. phone's unlocked", nextId: 'D2_N15'),
    ],
  ),
  'D2_N15': StoryNode(
    id: 'D2_N15',
    contactId: 'sally',
    text: const [
      "see? told you it'd be online somewhere",
      "honestly you'd still be staring at a locked screen without me",
      "i'm kind of good at this",
    ],
    choices: const [
      Choice(text: 'okay credit where it\'s due. thank you', nextId: 'D2_N16'),
      Choice(text: "you're enjoying this way too much", nextId: 'D2_N16'),
    ],
  ),
  'D2_N16': StoryNode(
    id: 'D2_N16',
    contactId: 'sally',
    text: const [
      'a little. let me have it',
      "anyway -- told you i'd be useful. remember that",
      'talk later ethan :)',
    ],
    choices: [_cont('D2_N18')],
  ),

  // --- Back to Mark. ---
  'D2_N18': StoryNode(
    id: 'D2_N18',
    contactId: 'mark',
    text: const [],
    choices: const [
      Choice(text: 'hey i talked to her', nextId: 'D2_N19'),
      Choice(text: 'mark. i did it', nextId: 'D2_N19'),
    ],
  ),
  'D2_N19': StoryNode(
    id: 'D2_N19',
    contactId: 'mark',
    text: const ['AND??'],
    choices: const [
      Choice(text: "it went fine. she's nice", nextId: 'D2_N20'),
      Choice(
          text: 'good i think. she kept asking about the phone though',
          nextId: 'D2_N20_PHONE'),
    ],
  ),
  'D2_N20': StoryNode(
    id: 'D2_N20',
    contactId: 'mark',
    text: const [
      'just fine??',
      'did she seem into it or',
    ],
    choices: const [
      Choice(
          text:
              'honestly she seemed more interested in the phone than me',
          nextId: 'D2_N21'),
      Choice(
          text: 'i mean maybe. she kept asking what was on the phone',
          nextId: 'D2_N21'),
    ],
  ),
  'D2_N20_PHONE': StoryNode(
    id: 'D2_N20_PHONE',
    contactId: 'mark',
    text: const ['the phone??'],
    choices: const [
      Choice(
          text:
              'like what was on it, where i found it. more than she asked about me lol',
          nextId: 'D2_N21'),
      Choice(
          text: 'yeah she wanted to know everything about it. kind of weird',
          nextId: 'D2_N21'),
    ],
  ),
  'D2_N21': StoryNode(
    id: 'D2_N21',
    contactId: 'mark',
    text: const [
      'a computer girl interested in a mysterious found phone',
      'honestly she sounds like she should be texting me',
    ],
    choices: const [
      // Charisma: the deadpan callback, not a try-hard burn.
      Choice(
          text: 'you literally found her number to give to me mark',
          nextId: 'D2_N22',
          charisma: true),
      Choice(text: 'bro you are not doing this', nextId: 'D2_N22'),
    ],
  ),
  'D2_N22': StoryNode(
    id: 'D2_N22',
    contactId: 'mark',
    text: const [
      "i'm just saying. theoretically we're very compatible",
      'anyway. text her again tomorrow. she likes you. the phone stuff was just an excuse to keep talking',
    ],
    choices: const [
      Choice(text: "you don't know that. goodnight mark", nextId: 'D2_END'),
      Choice(text: 'okay. night', nextId: 'D2_END'),
    ],
  ),
  // End of Day 2 / Chapter 1 — provider catches this for the closing fade.
  'D2_END': StoryNode(
    id: 'D2_END',
    contactId: 'mark',
    text: const ['i do know that. night ethan'],
    choices: const [],
  ),
};
