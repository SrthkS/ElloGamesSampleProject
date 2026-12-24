# Biscuit's Measuring Picnic 🐰📏🥛🌡️

A cutesy, read-aloud story game, built in Flutter, that teaches young learners (ages 3–8) **imperial measurement**.

| Stop on the map | Topic | Units |
|---|---|---|
| 📏 Ruler Road | Distance / length | inches, feet, yards, miles |
| 🍋 Lemonade Lake | Volume (fluids) | teaspoons, cups, pints, quarts, gallons |
| 🌡️ Weather Hill | Temperature | degrees Fahrenheit |

<p>
  <img src="docs/screenshots/story.png" width="150" alt="Biscuit tells the story under a picture of her picnic basket">
  <img src="docs/screenshots/map.png" width="150" alt="Map of Puddle Hollow with a winding path">
  <img src="docs/screenshots/lesson-foot.png" width="150" alt="Lesson: tapping to count 12 inches on a ruler">
  <img src="docs/screenshots/lesson-gallon.png" width="150" alt="Lesson: tapping to pour 4 quarts into a gallon">
  <img src="docs/screenshots/wrong-answer.png" width="150" alt="Three answer boxes, with a wrong answer faded out">
  <img src="docs/screenshots/finale.png" width="150" alt="The picnic with Biscuit's friends">
</p>

**[Watch a full playthrough](docs/playthrough.mp4)** (10 minutes, with sound). It was filmed in the web version, with scripted spoken answers.

## How it plays

Biscuit the bunny is always at the bottom of the screen, and does the talking. Everything else happens in one space above her: story pictures, lessons, the map, and the three answer boxes take turns there.

1. **Story.** Biscuit tells how the wind spilled her *Magic Measuring Bag* before her picnic, and asks for help.
2. **Map.** A path winds past three stops, which unlock in order, to the picnic. Finished stops can be replayed until the picnic.
3. **Short lessons, then a question.** Never more than two lesson pictures in a row. In many of them the child does the measuring: tap to count 12 inches, or pour 4 quarts into a gallon.
4. **Answer out loud, or tap.** Each answer box fills in as Biscuit says it. Then she pricks up her ears and listens. If she can't make out an answer twice, she suggests tapping.
5. **Feedback that teaches.** A right answer earns a star and a reason. A wrong one gets an explanation written for that mix-up and a hint; its box fades, so the child can't get stuck.

Progress and stars are saved on the device, so a child can stop and pick up where they left off. Reaching the picnic finishes the story, and the next game starts from the beginning with no stars.

## Design choices for early learners

- **Voice first:** many 3–6 year olds can't read yet, so the screen shows only pictures, numbers, and single words. With the sound off, captions appear and the game is played by tapping.
- **Private listening:** on phones, speech recognition is required to run on the device. If a phone can't do that, or the microphone isn't allowed, tapping still does everything. In a browser, speech may go to an online service, so use the web version for testing only.
- **Lip-sync:** Biscuit's mouth makes the vowel shapes of what she says. Her lips close for M, B and P. It uses exact timing from the recordings, or an estimate with the device's voice.
- **One warm voice:** every line is a recording of ElevenLabs' "Jessica", shipped with the app, so it plays offline. If a line has no recording, the device's own voice reads it.
- **Growth-mindset tone:** no timers, no lives, no "game over."
- **Simple, bright art:** big shapes and one focus per picture. The pictures and backgrounds were made with Nano Banana, Google's image generator. Biscuit is drawn in code so she can move and talk.
- **Diagrams are drawn in code**, so every count is exact: the foot ruler has 12 inches, and each quart fills a quarter of the gallon.
- **Accessible:** large touch targets, screen-reader labels, and calmer motion under the device's reduce-motion setting.

## Running it

Requires the Flutter SDK (3.50 or newer; the project uses the `material_ui` package).

```bash
flutter pub get
```

```bash
flutter run
```

`flutter run` asks which device to use: an iOS Simulator (macOS with Xcode), an Android emulator (Android Studio), or Chrome.

## Tests

```bash
flutter test
```

| File | What it checks |
|---|---|
| `test/content_test.dart` | One right answer per question; hints for every wrong one; correct conversions, taught before they are asked. |
| `test/game_controller_test.dart` | Game rules: talking, listening, tapping to measure, stars, saved progress, and playing without sound or a microphone. |
| `test/answer_match_test.dart` | Understanding spoken answers, such as "twelve", "12 inches", or "the top one". |
| `test/mouth_test.dart` | Mouth shapes follow the sound of a word, and lips close for M, B and P. |
| `test/narrator_test.dart` | Recorded clips play in order, and everything the game says has a recording with lip-sync timing. |
| `test/speech_text_test.dart` | Narration reads cleanly, with °F as "degrees Fahrenheit". |
| `test/app_widget_test.dart` | Full playthroughs on a phone, small phone, sideways phone, and tablet; the center is square; every picture and background loads. |

CI (`.github/workflows/flutter.yml`) runs `flutter analyze` and `flutter test` on every push.

## Project layout

```
lib/
  content/   story, lessons, questions, and every spoken line (plain Dart)
  game/      game_controller.dart: all game state and rules, no UI code
  services/  narrator (voice), ears (listening), answer_match, mouth (lip-sync), progress, sfx
  ui/        app.dart (layout), stage.dart (the space above Biscuit), map_view.dart, widgets/, visuals/
assets/      art, sound effects, and recorded voice
tool/        generate_voice.dart: records every line with ElevenLabs, with lip-sync timing
prototype/   the original single-file HTML version
```

To add a question or lesson, edit `lib/content/content.dart`. The tests flag missing hints, unclear answers, or a question without exactly one right answer.

After changing any spoken text, record the new lines. Only new or changed lines are recorded, which saves ElevenLabs credits; add `--dry-run` to see how many first. The tests fail until every line has a recording.

```bash
ELEVENLABS_API_KEY=... dart run tool/generate_voice.dart
```

## Next steps

- **Before publishing or selling:** the voice was recorded on ElevenLabs' free plan, which is for non-commercial use only.
- **Try it with children:** speech recognition is less reliable with young voices, so check how often they need to tap.
