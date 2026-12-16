# Biscuit's Measuring Picnic 🐰📏🥛🌡️

A cutesy, read-aloud story game, built in Flutter, that teaches young learners (ages 3–8) **imperial measurement**.

| Stop on the map | Topic | Units |
|---|---|---|
| 📏 Ruler Road | Distance / length | inches, feet, yards, miles |
| 🍋 Lemonade Lake | Volume (fluids) | teaspoons, cups, pints, quarts, gallons |
| 🌡️ Weather Hill | Temperature | degrees Fahrenheit |

<p>
  <img src="docs/screenshots/map.png" width="180" alt="Map of Puddle Hollow">
  <img src="docs/screenshots/lesson-foot.png" width="180" alt="Lesson: 12 inches make 1 foot">
  <img src="docs/screenshots/lesson-gallon.png" width="180" alt="Lesson: 4 quarts make 1 gallon">
  <img src="docs/screenshots/wrong-answer.png" width="180" alt="A wrong answer explains why and gives a hint">
  <img src="docs/screenshots/finale.png" width="180" alt="Picnic time finale">
</p>

## How it plays

1. **Story intro.** A gust of wind spills Biscuit the bunny's *Magic Measuring Bag* right before her Sunny Day Picnic. The child helps her find (and learn to use) her ruler, measuring cups, and thermometer.
2. **Map.** Three stops unlock in order, and the picnic is the finish line.
3. **Picture lesson first.** Each stop opens with 3–6 slides that explain the units and conversions with labeled diagrams:
   - *Distance:* an inch ≈ a ladybug → **12 inches = 1 foot** → **3 feet = 1 yard** → 1 mile ≈ 20 minutes of walking.
   - *Volume:* teaspoon → cup → **2 cups = 1 pint** → **2 pints = 1 quart** → **4 quarts = 1 gallon**.
   - *Temperature:* how a thermometer rises and falls → what °F means → 32 °F ice, 50 °F jacket, 70 °F just right, 90 °F beach.
4. **Multiple-choice practice.** Four questions per stop, each with three big picture choices in shuffled order. During a question, **📖 Peek at the lesson** opens the lesson and then returns to the same question, keeping the answers already tried.
5. **Feedback that teaches.**
   - ✅ *Correct:* a cheer, confetti, a star, and a one-line reason why it's right.
   - 🤔 *Wrong:* "Good try!", an explanation written for that specific wrong answer, and a 💡 hint. The wrong choice greys out, so the child can't get stuck.
6. **Finale.** A picnic celebration with every star the child earned.

## Design choices for early learners

- **Everything is read aloud** using the device's text-to-speech, because many 3–6 year olds are pre-readers. Each screen has "🔁 Read it again", and 🔊 turns sound off.
- **Growth-mindset tone:** no timers, no lives, no "game over." The explanations name the specific mix-up (a length unit versus a volume unit, a big number versus a small one).
- **Diagrams are drawn in code** (`CustomPainter`), so every count is exact: the foot ruler really has 12 inch marks, and the gallon really sits beside 4 quarts.
- **Accessible:** large touch targets, screen-reader labels on every button and diagram, and animations that turn off under the device's reduce-motion setting.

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

22 tests in four files, aimed at what matters most for a teaching game:

| File | What it checks |
|---|---|
| `test/content_test.dart` | Every question has exactly one right answer; every wrong answer has an explanation and a hint; the lessons state the correct conversions; quiz answers agree with the lessons. |
| `test/speech_text_test.dart` | Narration reads cleanly: no `**` markers or emoji, and °F is spoken as "degrees Fahrenheit". |
| `test/game_controller_test.dart` | Game rules: chapters unlock in order; wrong answers hint and can't be re-picked; right answers earn exactly one star; peeking at the lesson keeps the question state; sound off means silence. |
| `test/app_widget_test.dart` | The real screens on a phone-sized display: story → map → lesson → question, wrong/right feedback, a full playthrough to the picnic, and every diagram drawing without errors. |

CI (`.github/workflows/flutter.yml`) runs `flutter analyze` and `flutter test` on every push.

## Project layout

```
lib/
  content/   models.dart, content.dart — story, lessons, and questions (plain Dart)
  game/      game_controller.dart — all game state and rules, no UI code
  services/  narrator.dart (text-to-speech), sfx.dart (sound effects)
  ui/        app.dart (shell), screens/, widgets/ (bunny, buttons, confetti), visuals/ (lesson diagrams)
assets/sfx/  short generated sound effects
prototype/   the original single-file HTML version
```

To add a question or lesson slide, edit `lib/content/content.dart`. The content tests will flag missing hints or a question without exactly one right answer.

## Next steps

- **A warmer voice:** pre-record every line with a voice service (e.g. Google Gemini TTS or ElevenLabs) and ship the audio files. `Narrator` is an interface, so a recorded-voice version can replace `DeviceNarrator` without touching the game logic.
- **Illustrated story scenes:** AI-generated art for the story and backgrounds, keeping the code-drawn diagrams for anything with numbers.
