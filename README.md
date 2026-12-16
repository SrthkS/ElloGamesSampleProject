# Biscuit's Measuring Picnic 🐰📏🥛🌡️

A small, cutesy story game that teaches young learners (ages 3–8) **imperial measurement**:

| Stop on the map | Topic | Units |
|---|---|---|
| 📏 Ruler Road | Distance / length | inches, feet, yards (intro), miles |
| 🍋 Lemonade Lake | Volume (fluids) | teaspoons, cups, pints, quarts, gallons |
| 🌡️ Weather Hill | Temperature | degrees Fahrenheit |

**Play it:** open `index.html` in any browser. It's one self-contained file, with no build step and no downloads.

## How it plays

1. **Story intro.** A gust of wind spills Biscuit the bunny's *Magic Measuring Bag* right before her Sunny Day Picnic. The child is asked to help her find (and learn to use) her ruler, measuring cups, and thermometer.
2. **Map.** Puddle Hollow has three stops, unlocked in order, and the picnic is the finish line.
3. **Multiple-choice questions.** Each stop has 4 questions with 3 big, tappable picture choices. The choices are shuffled each time.
4. **Feedback that teaches.**
   - ✅ *Correct:* a cheer, confetti, a star, and a one-line reason why it's right, which reinforces the concept.
   - 🤔 *Wrong:* a friendly "Good try!", an explanation written for that specific wrong answer (for example, *"Gallons measure liquids, like a big jug of milk. They can't tell us how long something is!"*), and a 💡 hint that nudges toward the right answer. The wrong choice greys out, so the child can always reach the correct answer and never gets stuck.
5. **Finale.** A picnic celebration with every star the child earned.

## Design choices for early learners

- **Everything is read aloud** (Web Speech API) because many 3–6 year olds are pre-readers. Each screen has a "🔁 Read it again" button, and 🔊 turns sound off.
- **Growth-mindset tone:** no timers, no lives, no "game over," and no red ✗. Mistakes are treated as part of learning, and the explanations name the misconception (mixing up a length unit with a volume unit, or a big number with a small one).
- **Concrete anchors:** an inch ≈ a ladybug, a foot = one ruler (12, like a clock), a mile ≈ a 20-minute walk, 32 °F = ice, 85 °F = beach day.
- **Spiral connections:** some hints refer back to earlier ideas ("12 is how many inches are in a foot, remember?").
- **Accessible:** large touch targets, keyboard and focus support, ARIA live regions for feedback, and reduced-motion support.
- **Zero dependencies:** the character is inline SVG, the sound effects are synthesized with Web Audio, and the file works offline.

## Extending

All content lives in the `STORY` and `CHAPTERS` arrays at the top of the script. To add a question, add an object with `text`, `art`, and `options` (each with `label`, `emoji`, `why`, and either `correct: true` or a `hint`).
