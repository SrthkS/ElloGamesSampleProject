/// Every line the game can say out loud, in plain Dart.
///
/// Each line is recorded as one audio clip (see tool/generate_voice.dart), and
/// the game joins clips together at run time, e.g. "Yay!" + the explanation.
library;

import 'content.dart';
import 'models.dart';
import 'numbers.dart';

const kTitleLine = "Hi! I'm Biscuit! Tap me to play!";
const kMapStartLine = "Let's follow the path! Say go, or tap the glowing spot.";
const kMapNextLine = "Let's hop to the next spot on the path. Say go!";
const kMapDoneLine = 'Pick any spot to play it again!';

/// Asked after the choices, so the child knows it is their turn to talk.
const kAskLine = 'What do you think?';
const kDidntCatchLine = "Hmm, I didn't catch that. Can you say it again?";
const kTapLine = 'You can tap your answer, too!';
const kAlreadyTriedLine = 'We tried that one. Pick another one!';

const kFinaleOpening =
    'Hooray! Thanks to you, I measured the path with my ruler, poured the lemonade with my measuring cups, '
    'and checked the weather with my thermometer.';
const kFinaleClosing = "You're a Measuring Master!";

String starsLine(int stars) => 'You earned $stars stars!';

/// Said as the child taps to measure: "One!", "Two!", ...
String countLine(int n) {
  final word = numberWords(n);
  return '${word[0].toUpperCase()}${word.substring(1)}!';
}

String chapterIntroLine(Chapter c) => 'Yay, you found my ${c.tool}! ${c.intro}';

/// The last stop on the path always leads to the picnic.
String chapterDoneLine(Chapter c) => c.id == kChapters.last.id
    ? "You finished ${c.title}! We found all of my tools. Now it's picnic time!"
    : "You finished ${c.title}! My ${c.tool} can go back in my Magic Measuring Bag. Let's keep going!";

/// Answers are shuffled, so each one is its own recording.
String optionLine(AnswerOption o) => '${o.label}.';

String wrongAnswerLine(AnswerOption o) => "${o.why} Here's a hint: ${o.hint} Try again!";

/// One star per question.
int get kTotalStars => kChapters.fold(0, (sum, c) => sum + c.questions.length);

/// All lines to record, as the voice should read them, without duplicates.
Set<String> allNarrationLines() => {
      kTitleLine,
      for (final page in kStory) page.text,
      kMapStartLine,
      kMapNextLine,
      kMapDoneLine,
      kAskLine,
      kDidntCatchLine,
      kTapLine,
      kAlreadyTriedLine,
      ...kPraise,
      ...kNudge,
      for (final c in kChapters) ...[
        chapterIntroLine(c),
        for (final s in c.lesson) ...[
          s.text,
          for (var n = 1; n <= s.taps; n++) countLine(n),
        ],
        for (final q in c.questions) ...[
          q.text,
          for (final o in q.options) ...[optionLine(o), o.correct ? o.why : wrongAnswerLine(o)],
        ],
        chapterDoneLine(c),
      ],
      kFinaleOpening,
      starsLine(kTotalStars),
      kFinaleClosing,
    }.map(speechText).toSet();

final _emoji = RegExp(
  r'[\u{1F000}-\u{1FAFF}\u{2190}-\u{21FF}\u{2300}-\u{23FF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{20E3}]',
  unicode: true,
);

/// Turns on-screen text into words that a speech engine reads naturally:
/// drops `**bold**` markers and emoji, and says °F and ≈ as words.
String speechText(String text) => text
    .replaceAll('**', '')
    .replaceAll(_emoji, '')
    .replaceAll(RegExp(r'\s*°F'), ' degrees Fahrenheit')
    .replaceAll('≈', ' about ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
