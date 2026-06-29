import '../models/story_node.dart';
import '../models/choice.dart';

Choice _cont(String nextId) => Choice(text: 'Continue', nextId: nextId);

final Map<String, StoryNode> chapter3 = {
  // --- CHAPTER 3 START: 5:00 PM ---
  'c3_start': StoryNode(
    id: 'c3_start',
    text: const [],
    choices: const [Choice(text: 'hey you good', nextId: 'c3_sally_yeah')],
  ),
  'c3_sally_yeah': StoryNode(
    id: 'c3_sally_yeah',
    text: const ['yeah'],
    choices: const [
      Choice(text: 'how was the rest of your day', nextId: 'c3_rest_day'),
    ],
  ),
  'c3_rest_day': StoryNode(
    id: 'c3_rest_day',
    text: const ['fine. yours'],
    choices: const [
      Choice(text: 'pretty boring honestly', nextId: 'c3_boring'),
      Choice(text: 'same as always', nextId: 'c3_same'),
      Choice(text: "weird. couldn't stop thinking about stuff", nextId: 'c3_weird'),
    ],
  ),
  'c3_boring': StoryNode(
    id: 'c3_boring',
    text: const ['yeah'],
    choices: [_cont('c3_doing_tonight')],
  ),
  'c3_same': StoryNode(
    id: 'c3_same',
    text: const ['mm'],
    choices: [_cont('c3_doing_tonight')],
  ),
  'c3_weird': StoryNode(
    id: 'c3_weird',
    text: const ['like what'],
    choices: const [
      Choice(text: 'nothing specific. just one of those days', nextId: 'c3_weird_specific'),
      Choice(text: 'just things. you know how it is', nextId: 'c3_weird_things'),
    ],
  ),
  'c3_weird_specific': StoryNode(
    id: 'c3_weird_specific',
    text: const ['yeah', 'i know how it is'],
    choices: [_cont('c3_doing_tonight')],
  ),
  'c3_weird_things': StoryNode(
    id: 'c3_weird_things',
    text: const ['yeah', 'i know how it is'],
    choices: [_cont('c3_doing_tonight')],
  ),
  'c3_doing_tonight': StoryNode(
    id: 'c3_doing_tonight',
    text: const [],
    choices: const [
      Choice(text: 'you doing anything tonight', nextId: 'c3_sally_response'),
    ],
  ),
  'c3_sally_response': StoryNode(
    id: 'c3_sally_response',
    text: const ['probably not', 'you'],
    choices: const [
      Choice(text: 'nah just staying in', nextId: 'c3_staying_in'),
      Choice(text: "might text this guy mark you don't know him", nextId: 'c3_text_mark'),
      Choice(text: 'nothing. was hoping to talk actually', nextId: 'c3_talk_actually'),
    ],
  ),
  'c3_staying_in': StoryNode(
    id: 'c3_staying_in',
    choices: [_cont('c3_mark_start')],
  ),
  'c3_text_mark': StoryNode(
    id: 'c3_text_mark',
    text: const ['okay'],
    choices: const [
      Choice(text: "he's funny you'd hate him", nextId: 'c3_hate_him'),
    ],
  ),
  'c3_hate_him': StoryNode(
    id: 'c3_hate_him',
    text: const ['lol'],
    choices: [_cont('c3_mark_start')],
  ),
  'c3_talk_actually': StoryNode(
    id: 'c3_talk_actually',
    text: const ['...', "we're talking now"],
    choices: const [
      Choice(text: 'yeah', nextId: 'c3_talk_yeah'),
    ],
  ),
  'c3_talk_yeah': StoryNode(
    id: 'c3_talk_yeah',
    text: const ['i know'],
    choices: [_cont('c3_mark_start')],
  ),

  // --- MARK SECTION ---
  'c3_mark_start': StoryNode(
    id: 'c3_mark_start',
    contactId: 'mark',
    text: const [
      'brooo i just failed a practice test on purpose to see what would happen',
      "teacher didn't even notice💀",
    ],
    choices: const [
      Choice(text: 'you are actually insane', nextId: 'c3_mark_insane'),
      Choice(text: 'why would you do that', nextId: 'c3_mark_why'),
      Choice(text: 'did she say anything', nextId: 'c3_mark_say'),
    ],
  ),
  'c3_mark_insane': StoryNode(
    id: 'c3_mark_insane',
    contactId: 'mark',
    text: const [
      'i know i know',
      "okay but in my defense i've been doing these ethical hacking courses and my brain is just built different now",
      'like i see everything as a test',
    ],
    choices: [_cont('c3_mark_doing')],
  ),
  'c3_mark_why': StoryNode(
    id: 'c3_mark_why',
    contactId: 'mark',
    text: const [
      'for science ethan. for SCIENCE',
      'also these hacking courses i\'ve been taking are making me think differently about everything lol',
      'like everything is just a system you know',
    ],
    choices: [_cont('c3_mark_doing')],
  ),
  'c3_mark_say': StoryNode(
    id: 'c3_mark_say',
    contactId: 'mark',
    text: const [
      'NOTHING. she just moved on',
      'bro these ethical hacking courses are lowkey changing how i see people',
      'like everyone has patterns. everyone is predictable',
    ],
    choices: [_cont('c3_mark_doing')],
  ),
  'c3_mark_doing': StoryNode(
    id: 'c3_mark_doing',
    contactId: 'mark',
    text: const ['anyway what are you doing'],
    choices: const [
      Choice(text: 'talking to sally', nextId: 'c3_mark_sally'),
      Choice(text: 'nothing much', nextId: 'c3_mark_boring'),
      Choice(text: 'just chilling', nextId: 'c3_mark_boring'),
    ],
  ),
  'c3_mark_sally': StoryNode(
    id: 'c3_mark_sally',
    contactId: 'mark',
    text: const ['ohhhh', 'sally sally? crush sally?'],
    choices: const [
      Choice(text: 'shut up', nextId: 'c3_mark_shut_up'),
    ],
  ),
  'c3_mark_shut_up': StoryNode(
    id: 'c3_mark_shut_up',
    contactId: 'mark',
    text: const ['😭😭 bro just tell her already'],
    choices: const [
      Choice(text: 'i will not be taking questions at this time', nextId: 'c3_mark_news'),
    ],
  ),
  'c3_mark_boring': StoryNode(
    id: 'c3_mark_boring',
    contactId: 'mark',
    text: const ['boring', 'come online later we can play something'],
    choices: const [
      Choice(text: 'maybe', nextId: 'c3_mark_maybe'),
    ],
  ),
  'c3_mark_maybe': StoryNode(
    id: 'c3_mark_maybe',
    contactId: 'mark',
    text: const ['that means no 😭'],
    choices: [_cont('c3_mark_news')],
  ),
  'c3_mark_news': StoryNode(
    id: 'c3_mark_news',
    contactId: 'mark',
    text: const ['actually wait have you seen the news today'],
    choices: const [
      Choice(text: 'no what happened', nextId: 'c3_mark_park'),
      Choice(text: "no i've been offline all day", nextId: 'c3_mark_park'),
      Choice(text: 'no why', nextId: 'c3_mark_park'),
    ],
  ),
  'c3_mark_park': StoryNode(
    id: 'c3_mark_park',
    contactId: 'mark',
    text: const [
      'something about that old park on the east side',
      'apparently they found something there',
      "idk man it's probably nothing",
      'anyway come online later yeah',
    ],
    choices: const [
      Choice(text: 'yeah maybe', nextId: 'c3_sally_return'),
    ],
  ),

  // --- SALLY RETURN ---
  'c3_sally_return': StoryNode(
    id: 'c3_sally_return',
    text: const [],
    choices: const [Choice(text: 'sorry got distracted', nextId: 'c3_sally_fine')],
  ),
  'c3_sally_fine': StoryNode(
    id: 'c3_sally_fine',
    text: const ["it's fine"],
    choices: const [
      Choice(text: 'that was mark. he\'s an idiot but like. a good idiot', nextId: 'c3_sally_lol'),
    ],
  ),
  'c3_sally_lol': StoryNode(
    id: 'c3_sally_lol',
    text: const ['lol'],
    choices: const [
      Choice(text: 'hey can i ask you something', nextId: 'c3_ask_something'),
      Choice(text: 'he mentioned something about the park actually', nextId: 'c3_mention_park'),
      Choice(text: 'anyway. what are you thinking about tonight', nextId: 'c3_thinking_tonight'),
    ],
  ),
  'c3_ask_something': StoryNode(
    id: 'c3_ask_something',
    text: const ['yeah'],
    choices: const [
      Choice(text: 'you ever heard anything about that old park. the one on the east side', nextId: 'c3_ask_park'),
    ],
  ),
  'c3_ask_park': StoryNode(
    id: 'c3_ask_park',
    text: const ['...', 'why'],
    choices: const [
      Choice(text: 'just curious. mark mentioned it', nextId: 'c3_mark_mentioned'),
    ],
  ),
  'c3_mark_mentioned': StoryNode(
    id: 'c3_mark_mentioned',
    text: const ['what did he say'],
    choices: const [
      Choice(text: 'nothing specific. just that something happened there', nextId: 'c3_park_happened'),
    ],
  ),
  'c3_park_happened': StoryNode(
    id: 'c3_park_happened',
    text: const ['oh', "i don't really know anything about it"],
    choices: [_cont('c3_mom_start')],
  ),
  'c3_mention_park': StoryNode(
    id: 'c3_mention_park',
    text: const ['what about it'],
    choices: const [
      Choice(text: 'just that something happened there apparently', nextId: 'c3_happened_apparently'),
    ],
  ),
  'c3_happened_apparently': StoryNode(
    id: 'c3_happened_apparently',
    text: const ['something like what'],
    choices: const [
      Choice(text: "he didn't say. you know anything about it", nextId: 'c3_know_anything'),
    ],
  ),
  'c3_know_anything': StoryNode(
    id: 'c3_know_anything',
    text: const ['no', 'why would i'],
    choices: [_cont('c3_mom_start')],
  ),
  'c3_thinking_tonight': StoryNode(
    id: 'c3_thinking_tonight',
    text: const ['nothing probably', 'you'],
    choices: [_cont('c3_mom_start')],
  ),

  // --- MOM SECTION ---
  'c3_mom_start': StoryNode(
    id: 'c3_mom_start',
    contactId: 'mom',
    text: const ['ethan are you home'],
    choices: const [
      Choice(text: 'yeah', nextId: 'c3_mom_good'),
    ],
  ),
  'c3_mom_good': StoryNode(
    id: 'c3_mom_good',
    contactId: 'mom',
    text: const [
      'good. just saw something on the news. that old park near the east side',
      'they found a body there ethan',
    ],
    choices: const [
      Choice(text: 'wait what', nextId: 'c3_mom_what'),
      Choice(text: 'are you serious', nextId: 'c3_mom_serious'),
      Choice(text: '...what kind of body', nextId: 'c3_mom_kind'),
    ],
  ),
  'c3_mom_what': StoryNode(
    id: 'c3_mom_what',
    contactId: 'mom',
    text: const [
      "yes. they're not letting anyone near the area now",
      'police have it blocked off',
    ],
    choices: [_cont('c3_mom_stay_away')],
  ),
  'c3_mom_serious': StoryNode(
    id: 'c3_mom_serious',
    contactId: 'mom',
    text: const [
      "yes. it's all over the news right now",
      "they don't know much yet but the whole area is restricted",
    ],
    choices: [_cont('c3_mom_stay_away')],
  ),
  'c3_mom_kind': StoryNode(
    id: 'c3_mom_kind',
    contactId: 'mom',
    text: const [
      'ethan.',
      "just a body okay. that's all they said",
      'the whole park is off limits now',
    ],
    choices: [_cont('c3_mom_stay_away')],
  ),
  'c3_mom_stay_away': StoryNode(
    id: 'c3_mom_stay_away',
    contactId: 'mom',
    text: const [
      'i just want you to stay away from there okay',
      'i know you and your friends are always wandering around',
    ],
    choices: const [
      Choice(text: "yeah okay. i wasn't going there anyway", nextId: 'c3_mom_okay'),
      Choice(text: "mom i'm literally just at home", nextId: 'c3_mom_okay'),
      Choice(text: "okay i won't go. who was it", nextId: 'c3_mom_who'),
    ],
  ),
  'c3_mom_who': StoryNode(
    id: 'c3_mom_who',
    contactId: 'mom',
    text: const [
      "they haven't said yet",
      'please just stay away ethan. i mean it',
    ],
    choices: [_cont('c3_mom_okay')],
  ),
  'c3_mom_okay': StoryNode(
    id: 'c3_mom_okay',
    contactId: 'mom',
    choices: const [
      Choice(text: "okay mom. i won't go", nextId: 'c3_mom_love'),
    ],
  ),
  'c3_mom_love': StoryNode(
    id: 'c3_mom_love',
    contactId: 'mom',
    text: const [
      "thank you. i'll be home by 7. there's food in the fridge",
      'love you 💙',
    ],
    choices: const [
      Choice(text: 'love you too', nextId: 'c3_sally_return_2'),
    ],
  ),

  // --- SALLY RETURN 2 ---
  'c3_sally_return_2': StoryNode(
    id: 'c3_sally_return_2',
    text: const [],
    choices: const [Choice(text: 'hey sorry again', nextId: 'c3_sally_okay_2')],
  ),
  'c3_sally_okay_2': StoryNode(
    id: 'c3_sally_okay_2',
    text: const ["it's okay", 'everything alright'],
    choices: const [
      Choice(text: 'yeah. just my mom', nextId: 'c3_just_mom'),
      Choice(text: 'did you see the news today', nextId: 'c3_news_today'),
      Choice(text: 'yeah. hey sally', nextId: 'c3_hey_sally'),
      Choice(text: 'actually. no. not really', nextId: 'c3_not_really'),
    ],
  ),
  'c3_just_mom': StoryNode(
    id: 'c3_just_mom',
    text: const ['okay'],
    choices: [_cont('c3_messing_me')],
  ),
  'c3_not_really': StoryNode(
    id: 'c3_not_really',
    text: const ["what's wrong"],
    choices: const [
      Choice(text: 'nothing. forget it', nextId: 'c3_forget_it'),
    ],
  ),
  'c3_forget_it': StoryNode(
    id: 'c3_forget_it',
    text: const ['ethan'],
    choices: const [
      Choice(text: "seriously it's fine", nextId: 'c3_messing_me'),
    ],
  ),
  'c3_news_today': StoryNode(
    id: 'c3_news_today',
    text: const ['...which part'],
    choices: const [
      Choice(text: 'the park', nextId: 'c3_the_park'),
    ],
  ),
  'c3_the_park': StoryNode(
    id: 'c3_the_park',
    text: const ['oh', 'yeah', 'i saw'],
    choices: const [
      Choice(text: "you saw and you didn't say anything", nextId: 'c3_didnt_say'),
    ],
  ),
  'c3_didnt_say': StoryNode(
    id: 'c3_didnt_say',
    text: const ['what was i supposed to say'],
    choices: [_cont('c3_messing_me')],
  ),
  'c3_hey_sally': StoryNode(
    id: 'c3_hey_sally',
    text: const ['yeah'],
    choices: const [
      Choice(text: 'that park i keep mentioning', nextId: 'c3_park_mentioning'),
    ],
  ),
  'c3_park_mentioning': StoryNode(
    id: 'c3_park_mentioning',
    text: const [],
    choices: const [
      Choice(text: 'they found a body there', nextId: 'c3_sally_know'),
    ],
  ),
  'c3_sally_know': StoryNode(
    id: 'c3_sally_know',
    text: const ['...', 'i know'],
    choices: [_cont('c3_messing_me')],
  ),
  'c3_messing_me': StoryNode(
    id: 'c3_messing_me',
    text: const [],
    choices: const [
      Choice(text: "it's kind of messing with me honestly", nextId: 'c3_messing_me_options'),
    ],
  ),
  'c3_messing_me_options': StoryNode(
    id: 'c3_messing_me_options',
    text: const [],
    choices: const [
      Choice(text: "i don't know why. i've never even been there", nextId: 'c3_messing_why'),
      Choice(text: 'something about it just feels off', nextId: 'c3_messing_why'),
      Choice(text: "like i keep thinking about it and i don't know why", nextId: 'c3_messing_why'),
    ],
  ),
  'c3_messing_why': StoryNode(
    id: 'c3_messing_why',
    text: const ['yeah', 'some places are just like that'],
    choices: [_cont('c3_leave_alone')],
  ),
  'c3_leave_alone': StoryNode(
    id: 'c3_leave_alone',
    text: const ['ethan', 'just leave the park alone okay'],
    choices: const [
      Choice(text: "yeah. you're probably right", nextId: 'c3_ask_weird'),
      Choice(text: 'why does everyone keep saying that', nextId: 'c3_everyone_saying'),
      Choice(text: 'what do you know about it sally', nextId: 'c3_what_know'),
    ],
  ),
  'c3_everyone_saying': StoryNode(
    id: 'c3_everyone_saying',
    text: const ['who else said that'],
    choices: const [
      Choice(text: 'my mom', nextId: 'c3_mom_said'),
    ],
  ),
  'c3_mom_said': StoryNode(
    id: 'c3_mom_said',
    text: const ['...', 'smart woman'],
    choices: [_cont('c3_ask_weird')],
  ),
  'c3_what_know': StoryNode(
    id: 'c3_what_know',
    text: const [
      'nothing',
      "i just mean it's not worth thinking about",
      'bad things happen in places and then the places just. carry it',
      'you know',
    ],
    choices: [_cont('c3_ask_weird')],
  ),
  'c3_ask_weird': StoryNode(
    id: 'c3_ask_weird',
    text: const [],
    choices: const [
      Choice(text: 'hey can i ask you something weird', nextId: 'c3_sally_sure'),
    ],
  ),
  'c3_sally_sure': StoryNode(
    id: 'c3_sally_sure',
    text: const ['sure'],
    choices: [_cont('c3_decided')],
  ),
  'c3_decided': StoryNode(
    id: 'c3_decided',
    text: const [],
    choices: const [
      Choice(text: "do you ever get the feeling like something's already decided. like no matter what you do, something's already been decided for you", nextId: 'c3_decided_response'),
    ],
  ),
  'c3_decided_response': StoryNode(
    id: 'c3_decided_response',
    text: const [
      'yeah',
      'actually',
      'all the time',
      '...',
      'i have to go eat',
      'talk later ethan',
    ],
    choices: const [
      Choice(text: 'yeah. talk later', nextId: 'c3_end_offline'),
      Choice(text: 'hey sally', nextId: 'c3_end_hey'),
      Choice(text: 'okay. goodnight', nextId: 'c3_end_offline'),
    ],
  ),
  'c3_end_hey': StoryNode(
    id: 'c3_end_hey',
    text: const ['yeah?'],
    choices: const [
      Choice(text: 'nothing. nevermind', nextId: 'c3_end_nvm'),
    ],
  ),
  'c3_end_nvm': StoryNode(
    id: 'c3_end_nvm',
    text: const ['...okay', 'goodnight ethan'],
    choices: [_cont('c3_end_offline')],
  ),
  'c3_end_offline': StoryNode(
    id: 'c3_end_offline',
    text: const [],
    choices: const [], // End of chapter / end of current content
  ),
};
