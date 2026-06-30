import '../models/story_node.dart';
import '../models/choice.dart';
import 'chapter1.dart';
import 'chapter2.dart';
import 'chapter3.dart';

// Helper for the recurring "Continue" auto-advance choice.
Choice _cont(String nextId) => Choice(text: 'Continue', nextId: nextId);

final Map<String, StoryNode> sallyStory = {
  'start': StoryNode(
    id: 'start',
    text: const [
      'oh hey ethan.',
      'um, maybe? kinda busy with homework rn tbh 📚',
      'whats up?',
    ],
    choices: const [
      Choice(text: 'Just wanted to say hi.', nextId: 'just_hi'),
      Choice(text: 'You always studying lol. Take a break?', nextId: 'take_break'),
      Choice(text: 'I heard something weird about the old park.', nextId: 'weird_park'),
    ],
  ),
  'just_hi': StoryNode(
    id: 'just_hi',
    text: const [
      'aww lol',
      'thats actually kinda sweet',
      "you could've just called tho 😭",
    ],
    choices: const [
      Choice(text: 'Calling is scary', nextId: 'awkward'),
      Choice(text: 'Texting feels easier idk', nextId: 'awkward'),
    ],
  ),
  'awkward': StoryNode(
    id: 'awkward',
    text: const [
      "omg you're so awkward 💀 i mean that nicely",
      "okay fine i'll take a little break",
      'what do you wanna talk about?',
      "actually wait... i really should finish this first 😩",
      'anyway i should get back to this homework',
      'but hey',
      'text me later tonight? like after 10?',
    ],
    choices: const [
      Choice(text: 'Yeah for sure 👍', nextId: 'talk_later_ok'),
      Choice(text: 'Why after 10?', nextId: 'talk_later_why'),
    ],
  ),
  'take_break': StoryNode(
    id: 'take_break',
    text: const [
      'EXCUSE ME i study like twice a week',
      "i'm not even that smart i just pretend",
      "okay fine maybe a small break won't kill me",
    ],
    choices: const [
      Choice(text: "See? I'm a good influence", nextId: 'good_influence'),
      Choice(text: "Finally. I was worried you'd say no.", nextId: 'nervous_cute'),
    ],
  ),
  'good_influence': StoryNode(
    id: 'good_influence',
    text: const [
      "lmaooo sure ethan, you're SO helpful 🙄❤️",
      'anyway i should get back to this homework',
      'but hey',
      'text me later tonight? like after 10?',
    ],
    choices: const [
      Choice(text: 'Yeah for sure 👍', nextId: 'talk_later_ok'),
      Choice(text: 'Why after 10?', nextId: 'talk_later_why'),
    ],
  ),
  'nervous_cute': StoryNode(
    id: 'nervous_cute',
    text: const [
      "wait were you actually nervous?? that's cute omg",
      'anyway i should get back to this homework',
      'but hey',
      'text me later tonight? like after 10?',
    ],
    choices: const [
      Choice(text: 'Yeah for sure 👍', nextId: 'talk_later_ok'),
      Choice(text: 'Why after 10?', nextId: 'talk_later_why'),
    ],
  ),
  'weird_park': StoryNode(
    id: 'weird_park',
    text: const [
      'wait what',
      'like what kind of weird',
      "...actually nvm i don't wanna know i'm trying to sleep tonight 😭",
    ],
    choices: const [
      Choice(text: 'Haha nevermind, forget I said it', nextId: 'scare_me'),
      Choice(text: "It's probably nothing", nextId: 'scare_me'),
    ],
  ),
  'scare_me': StoryNode(
    id: 'scare_me',
    text: const [
      "ethan i swear if you're trying to scare me",
      '😐',
      '...',
      'okay what did you hear',
      'actually nvm dont tell me rn',
      'anyway i should get back to this homework',
      'but hey',
      'text me later tonight? like after 10?',
    ],
    choices: const [
      Choice(text: 'Yeah for sure 👍', nextId: 'talk_later_ok'),
      Choice(text: 'Why after 10?', nextId: 'talk_later_why'),
    ],
  ),
  'talk_later_ok': StoryNode(
    id: 'talk_later_ok',
    text: const ['🙂 okay. talk later ethan.'],
    choices: const [],
  ),
  'talk_later_why': StoryNode(
    id: 'talk_later_why',
    text: const [
      'idk i just feel more like myself at night lol',
      'talk later 🙂',
    ],
    choices: const [],
  ),

  // --- CHAPTER 1: After 10 ---
  'c1_start': StoryNode(
    id: 'c1_start',
    text: const ['im free'],
    choices: const [
      Choice(text: 'oh hey, thought you forgot', nextId: 'c1_forgot'),
      Choice(text: 'took you long enough lol', nextId: 'c1_long_enough'),
      Choice(text: 'hey', nextId: 'c1_hey'),
    ],
  ),
  'c1_forgot': StoryNode(
    id: 'c1_forgot',
    text: const [
      "lmaooo i said after 10 and it's literally 10:10",
      'i was on time ethan',
    ],
    choices: [_cont('c1_doing_evening')],
  ),
  'c1_long_enough': StoryNode(
    id: 'c1_long_enough',
    text: const [
      '😐 i was doing homework',
      "you're lucky i texted at all",
    ],
    choices: [_cont('c1_doing_evening')],
  ),
  'c1_hey': StoryNode(
    id: 'c1_hey',
    text: const [
      'hey 😊',
      "glad you're still up",
    ],
    choices: [_cont('c1_doing_evening')],
  ),
  'c1_doing_evening': StoryNode(
    id: 'c1_doing_evening',
    text: const ['so what were you doing all evening'],
    choices: const [
      Choice(text: 'nothing really. just thinking', nextId: 'c1_thinking'),
      Choice(text: "watching something but i couldn't focus", nextId: 'c1_watching'),
      Choice(text: 'waiting honestly', nextId: 'c1_waiting'),
    ],
  ),
  'c1_thinking': StoryNode(
    id: 'c1_thinking',
    text: const ['thinking about what'],
    choices: const [
      Choice(text: 'stuff idk. you know how it is', nextId: 'c1_thinking_stuff'),
      Choice(text: 'just random things. nothing important', nextId: 'c1_thinking_random'),
    ],
  ),
  'c1_thinking_stuff': StoryNode(
    id: 'c1_thinking_stuff',
    text: const [
      'yeah i get that',
      'i do that too sometimes. just sit there with my brain going',
    ],
    choices: [_cont('c1_random_q')],
  ),
  'c1_thinking_random': StoryNode(
    id: 'c1_thinking_random',
    text: const [
      'yeah i get that',
      'i do that too sometimes. just sit there with my brain going',
    ],
    choices: [_cont('c1_random_q')],
  ),
  'c1_watching': StoryNode(
    id: 'c1_watching',
    text: const [
      'same honestly',
      'i tried watching something earlier and i kept zoning out',
    ],
    choices: [_cont('c1_random_q')],
  ),
  'c1_waiting': StoryNode(
    id: 'c1_waiting',
    text: const ['...waiting for what'],
    choices: const [
      Choice(text: 'idk. for something to happen i guess', nextId: 'c1_waiting_idk'),
      Choice(text: 'this. talking to someone', nextId: 'c1_waiting_this'),
    ],
  ),
  'c1_waiting_idk': StoryNode(
    id: 'c1_waiting_idk',
    text: const ['oh', 'fair enough'],
    choices: [_cont('c1_random_q')],
  ),
  'c1_waiting_this': StoryNode(
    id: 'c1_waiting_this',
    text: const [
      'oh',
      "that's... yeah okay 😊",
      'same tbh',
    ],
    choices: [_cont('c1_random_q')],
  ),
  'c1_random_q': StoryNode(
    id: 'c1_random_q',
    text: const [
      'can i ask you something kinda random',
      'like not weird just. idk. random',
    ],
    choices: const [
      Choice(text: 'go for it', nextId: 'c1_close'),
      Choice(text: "now i'm nervous lol", nextId: 'c1_nervous'),
      Choice(text: 'depends on how random', nextId: 'c1_depends'),
    ],
  ),
  'c1_nervous': StoryNode(
    id: 'c1_nervous',
    text: const ["omg it's not bad ethan calm down 😭"],
    choices: [_cont('c1_close')],
  ),
  'c1_depends': StoryNode(
    id: 'c1_depends',
    text: const [
      "it's pretty random",
      'like a 7 out of 10 random',
    ],
    choices: [_cont('c1_close')],
  ),
  'c1_close': StoryNode(
    id: 'c1_close',
    text: const [
      "do you think we're close",
      'like as friends. do you think we actually know each other',
    ],
    choices: const [
      Choice(text: 'yeah i think so. more than most people', nextId: 'c1_close_yeah'),
      Choice(text: "honestly? i'm not sure. i want to be", nextId: 'c1_close_not_sure'),
      Choice(text: "what's making you think about that", nextId: 'c1_close_why'),
    ],
  ),
  'c1_close_yeah': StoryNode(
    id: 'c1_close_yeah',
    text: const [
      'yeah',
      'i feel like you actually listen when i talk',
      'some people just wait for their turn to speak you know',
    ],
    choices: [_cont('c1_know_about_me')],
  ),
  'c1_close_not_sure': StoryNode(
    id: 'c1_close_not_sure',
    text: const [
      '...want to be?',
      'what does that mean',
    ],
    choices: const [
      Choice(text: 'just like. closer in general idk', nextId: 'c1_want_closer'),
      Choice(text: "i feel like there's still stuff i don't know about you", nextId: 'c1_stuff_unknown'),
    ],
  ),
  'c1_want_closer': StoryNode(
    id: 'c1_want_closer',
    text: const ['hm', 'yeah maybe'],
    choices: [_cont('c1_know_about_me')],
  ),
  'c1_stuff_unknown': StoryNode(
    id: 'c1_stuff_unknown',
    text: const [
      'hm',
      'yeah there probably is',
      "stuff i don't really show people",
    ],
    choices: [_cont('c1_know_about_me')],
  ),
  'c1_close_why': StoryNode(
    id: 'c1_close_why',
    text: const [
      'idk',
      'i was just thinking about who actually knows me',
      'like really knows me',
      'and the list is pretty short',
    ],
    choices: [_cont('c1_know_about_me')],
  ),
  'c1_know_about_me': StoryNode(
    id: 'c1_know_about_me',
    text: const [
      "what's something you think you know about me",
      "that like. most people don't notice",
    ],
    choices: const [
      Choice(text: "you get quiet when something's actually bothering you. like really quiet", nextId: 'c1_notice_quiet'),
      Choice(text: "you make jokes when you're uncomfortable", nextId: 'c1_notice_jokes'),
      Choice(text: "i don't know if i should say", nextId: 'c1_notice_hesitant'),
    ],
  ),
  'c1_notice_quiet': StoryNode(
    id: 'c1_notice_quiet',
    text: const [
      '...',
      'yeah',
      "i didn't think you noticed that",
    ],
    choices: [_cont('c1_scary_observation')],
  ),
  'c1_notice_jokes': StoryNode(
    id: 'c1_notice_jokes',
    text: const [
      'omg',
      "that's so true and i hate that you see that",
      '😭',
    ],
    choices: [_cont('c1_scary_observation')],
  ),
  'c1_notice_hesitant': StoryNode(
    id: 'c1_notice_hesitant',
    text: const ['now you HAVE to say it'],
    choices: const [
      Choice(text: 'you seem lonely sometimes. even around people', nextId: 'c1_notice_lonely'),
      Choice(text: 'you care a lot more than you let on', nextId: 'c1_notice_care'),
    ],
  ),
  'c1_notice_lonely': StoryNode(
    id: 'c1_notice_lonely',
    text: const [
      'ethan',
      'why are you so',
      'ugh',
      'okay yeah. both of those are true',
    ],
    choices: [_cont('c1_scary_observation')],
  ),
  'c1_notice_care': StoryNode(
    id: 'c1_notice_care',
    text: const [
      'ethan',
      'why are you so',
      'ugh',
      'okay yeah. both of those are true',
    ],
    choices: [_cont('c1_scary_observation')],
  ),
  'c1_scary_observation': StoryNode(
    id: 'c1_scary_observation',
    text: const [
      "that's kind of scary actually",
      'that someone sees that',
      'is that weird to say',
    ],
    choices: const [
      Choice(text: "no. i think it's a good kind of scary", nextId: 'c1_good_scary'),
      Choice(text: 'not weird. i get it', nextId: 'c1_good_scary'),
    ],
  ),
  'c1_good_scary': StoryNode(
    id: 'c1_good_scary',
    text: const [
      'yeah',
      'good kind of scary',
      'i like that',
      '...',
      'hey ethan',
      "i'm glad you texted me earlier",
    ],
    choices: const [
      Choice(text: 'me too', nextId: 'c1_glad_too'),
      Choice(text: 'you texted me actually. just now lol', nextId: 'c1_glad_you_texted'),
      Choice(text: "i almost didn't", nextId: 'c1_glad_almost_didnt'),
    ],
  ),
  'c1_glad_too': StoryNode(
    id: 'c1_glad_too',
    text: const ['😊'],
    choices: [_cont('c1_sleep_soon')],
  ),
  'c1_glad_you_texted': StoryNode(
    id: 'c1_glad_you_texted',
    text: const ['you know what i mean 😭'],
    choices: [_cont('c1_sleep_soon')],
  ),
  'c1_glad_almost_didnt': StoryNode(
    id: 'c1_glad_almost_didnt',
    text: const ['why'],
    choices: const [
      Choice(text: "didn't want to bother you", nextId: 'c1_bother'),
      Choice(text: "wasn't sure you'd want to talk", nextId: 'c1_bother'),
    ],
  ),
  'c1_bother': StoryNode(
    id: 'c1_bother',
    text: const [
      'ethan i literally told you to text me',
      'i wanted to talk to you',
    ],
    choices: [_cont('c1_sleep_soon')],
  ),
  'c1_sleep_soon': StoryNode(
    id: 'c1_sleep_soon',
    text: const [
      'okay i should actually sleep',
      "it's almost 11",
    ],
    choices: const [
      Choice(text: 'yeah. goodnight sally', nextId: 'c1_gn_normal'),
      Choice(text: 'already?', nextId: 'c1_gn_already'),
      Choice(text: 'same. talk tomorrow?', nextId: 'c1_gn_normal'),
    ],
  ),
  'c1_gn_normal': StoryNode(
    id: 'c1_gn_normal',
    text: const [
      'goodnight ethan 🙂',
      'talk tomorrow',
    ],
    choices: [_cont('c1_one_more_thing')],
  ),
  'c1_gn_already': StoryNode(
    id: 'c1_gn_already',
    text: const [
      "yeah i'm tired",
      'goodnight ethan 🙂',
      'talk tomorrow',
    ],
    choices: [_cont('c1_one_more_thing')],
  ),
  'c1_one_more_thing': StoryNode(
    id: 'c1_one_more_thing',
    text: const [
      '...',
      'hey one more thing',
      'do you ever get the feeling',
      "like something's just. off",
      "like everything's normal but something underneath isn't",
    ],
    choices: const [
      Choice(text: 'sometimes yeah. why?', nextId: 'c1_off_why'),
      Choice(text: 'what do you mean', nextId: 'c1_off_mean'),
      Choice(text: '...right now?', nextId: 'c1_off_now'),
    ],
  ),
  'c1_off_why': StoryNode(
    id: 'c1_off_why',
    text: const [
      "nvm lol i'm just tired",
      'goodnight for real this time 🙂',
    ],
    choices: const [],
  ),
  'c1_off_mean': StoryNode(
    id: 'c1_off_mean',
    text: const [
      "nvm lol i'm just tired",
      'goodnight for real this time 🙂',
    ],
    choices: const [],
  ),
  'c1_off_now': StoryNode(
    id: 'c1_off_now',
    text: const [
      "nvm lol i'm just tired",
      'goodnight for real this time 🙂',
    ],
    choices: const [],
  ),
};

/// The full story = redesigned Chapter 1 + legacy (prologue + ch2 + ch3),
/// merged. Chapter 1's ids (D1_*, D2_*) don't collide with the legacy ids.
final Map<String, StoryNode> fullStory = {
  ...chapter1,
  ...sallyStory,
  ...chapter2,
  ...chapter3,
};
