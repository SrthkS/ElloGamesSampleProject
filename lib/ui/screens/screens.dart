import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../content/models.dart';
import '../../game/game_controller.dart';
import '../theme.dart';
import '../visuals/lesson_visuals.dart';
import '../widgets/bunny.dart';
import '../widgets/common.dart';

const _gap = SizedBox(height: 16);

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    return Column(children: [
      const Bunny(),
      const SizedBox(height: 8),
      const Heading("Biscuit's", size: 44),
      const Heading('Measuring Picnic', size: 44, color: Palette.coral),
      const SizedBox(height: 10),
      const Text(
        'A story game about how long, how much, and how warm!',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 20, color: Palette.softInk),
      ),
      const SizedBox(height: 24),
      BigButton(key: const Key('start'), label: "▶  Let's Play!", onPressed: game.start),
      const SizedBox(height: 28),
      const Text(
        'For grown-ups: made for ages 3–8. Every screen is read aloud (tap 🔊 to turn it off). '
        'Each stop starts with a short picture lesson, then practice questions. '
        'There are no timers and no "game over." Wrong answers explain why and nudge toward the right one.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15, color: Palette.softInk, height: 1.5),
      ),
    ]);
  }
}

class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final page = game.story[game.storyPage];
    final last = game.storyPage == game.story.length - 1;
    return Column(children: [
      Bunny(size: 110, mood: game.storyPage == 2 ? BunnyMood.think : BunnyMood.bounce),
      _gap,
      SpeechBubble(emoji: page.emoji, text: page.text),
      ReadAgainButton(onPressed: game.readAgain),
      last
          ? BigButton.green(key: const Key('next'), label: "Yes! I'll help! 🐰", onPressed: game.nextStoryPage)
          : BigButton(key: const Key('next'), label: 'Next  ➜', onPressed: game.nextStoryPage),
      _gap,
      Dots(count: game.story.length, active: game.storyPage),
    ]);
  }
}

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    return Column(children: [
      const Heading('Puddle Hollow Map'),
      const SizedBox(height: 8),
      Text(game.mapMessage, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, color: Palette.softInk)),
      const SizedBox(height: 18),
      for (var i = 0; i < game.chapters.length; i++) ...[
        _MapStop(
          key: Key('stop-$i'),
          emoji: game.chapters[i].emoji,
          color: Color(game.chapters[i].color),
          title: game.chapters[i].title,
          subtitle: game.chapters[i].subtitle,
          badge: game.isCompleted(i) ? '⭐' : (game.isUnlocked(i) ? '👉' : '🔒'),
          highlighted: i == game.nextChapterIndex,
          enabled: game.isUnlocked(i),
          onTap: () => game.openChapter(i),
        ),
        const SizedBox(height: 16),
      ],
      const _MapStop(
        emoji: '🧺',
        color: Color(0xFFFFE0EA),
        title: 'Picnic Meadow',
        subtitle: 'The party waits for you!',
        badge: '',
        enabled: true,
      ),
    ]);
  }
}

class _MapStop extends StatelessWidget {
  const _MapStop({
    super.key,
    required this.emoji,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.enabled,
    this.highlighted = false,
    this.onTap,
  });

  final String emoji, title, subtitle, badge;
  final Color color;
  final bool enabled, highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final status = badge == '⭐' ? 'Finished!' : (highlighted ? 'Tap to play.' : (onTap == null ? '' : 'Locked.'));
    return Semantics(
      button: onTap != null,
      enabled: enabled,
      label: '$title. $subtitle $status',
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: Palette.card,
              borderRadius: BorderRadius.circular(28),
              boxShadow: kCardShadow,
              border: highlighted ? Border.all(color: Palette.sun, width: 5) : null,
            ),
            child: Row(children: [
              Container(
                width: 72,
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text(emoji, style: const TextStyle(fontSize: 44)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                  Text(subtitle, style: const TextStyle(fontSize: 16, color: Palette.softInk)),
                ]),
              ),
              Text(badge, style: const TextStyle(fontSize: 32)),
            ]),
          ),
        ),
      ),
    );
  }
}

class ChapterIntroScreen extends StatelessWidget {
  const ChapterIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final c = game.chapter;
    return Column(children: [
      PlaceLabel('${c.emoji} ${c.title}'),
      const Bunny(size: 110),
      _gap,
      SpeechBubble(emoji: '${c.emoji}✨', text: game.chapterIntroText),
      ReadAgainButton(onPressed: game.readAgain),
      BigButton.blue(key: const Key('go'), label: 'Teach me! 📖', onPressed: game.startLesson),
    ]);
  }
}

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final c = game.chapter;
    final s = game.slide;
    final nextLabel = !game.isLastLessonSlide
        ? 'Next  ▶'
        : (game.reviewing ? 'Back to my question ↩' : "Let's practice! ✏️");
    return Column(children: [
      PlaceLabel('📖 Learn · ${c.title} · ${game.lessonIndex + 1} of ${c.lesson.length}'),
      const SizedBox(height: 6),
      Heading(s.title, size: 30),
      const SizedBox(height: 12),
      SoftCard(padding: const EdgeInsets.all(16), child: Center(child: LessonDiagram(s.visual))),
      _gap,
      SoftCard(child: BoldText(s.text, style: const TextStyle(fontSize: 21, height: 1.45))),
      ReadAgainButton(onPressed: game.readAgain),
      Wrap(spacing: 14, runSpacing: 14, alignment: WrapAlignment.center, children: [
        if (game.lessonIndex > 0) BigButton.ghost(key: const Key('back'), label: '◀  Back', onPressed: game.previousSlide),
        game.isLastLessonSlide
            ? BigButton.green(key: const Key('next'), label: nextLabel, onPressed: game.nextSlide)
            : BigButton.blue(key: const Key('next'), label: nextLabel, onPressed: game.nextSlide),
      ]),
      _gap,
      Dots(count: c.lesson.length, active: game.lessonIndex),
    ]);
  }
}

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  final _feedbackKey = GlobalKey();
  AnswerOption? _seenPick;

  void _revealFeedback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _feedbackKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(ctx, alignment: 0.6, duration: const Duration(milliseconds: 300));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final c = game.chapter;
    final q = game.question;
    final pick = game.lastPick;
    if (pick != null && (pick != _seenPick || game.solved)) _revealFeedback();
    _seenPick = pick;

    return Column(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: LinearProgressIndicator(
          value: (game.questionIndex + (game.solved ? 1 : 0)) / c.questions.length,
          minHeight: 16,
          color: Palette.mintDeep,
          backgroundColor: const Color(0xFFEAE5F6),
          semanticsLabel: 'Progress',
        ),
      ),
      const SizedBox(height: 8),
      PlaceLabel('${c.emoji} ${c.title} · ${game.questionIndex + 1} of ${c.questions.length}'),
      ExcludeSemantics(
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(q.art, style: const TextStyle(fontSize: 64))),
      ),
      Text(
        q.text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.3),
      ),
      Wrap(alignment: WrapAlignment.center, children: [
        ReadAgainButton(onPressed: game.readAgain),
        ReadAgainButton(key: const Key('peek'), label: '📖 Peek at the lesson', onPressed: game.peekAtLesson),
      ]),
      for (var i = 0; i < game.options.length; i++) ...[
        _ChoiceTile(
          key: Key('choice-$i'),
          letter: GameController.letters[i],
          option: game.options[i],
          state: game.solved && game.options[i].correct
              ? _ChoiceState.right
              : game.wrongPicks.contains(game.options[i])
                  ? _ChoiceState.wrong
                  : (game.solved ? _ChoiceState.disabled : _ChoiceState.open),
          onTap: () => game.choose(game.options[i]),
        ),
        const SizedBox(height: 14),
      ],
      if (pick != null)
        _Feedback(
          key: _feedbackKey,
          correct: pick.correct,
          title: game.feedbackTitle,
          why: pick.why,
          hint: pick.hint,
        ),
      if (game.solved) ...[
        const SizedBox(height: 8),
        const Bunny(size: 100, mood: BunnyMood.cheer),
        BigButton.green(
          key: const Key('next'),
          label: game.isLastQuestion ? 'Finish! 🏁' : 'Next question  ➜',
          onPressed: game.nextQuestion,
        ),
      ],
    ]);
  }
}

enum _ChoiceState { open, wrong, right, disabled }

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({super.key, required this.letter, required this.option, required this.state, required this.onTap});
  final String letter;
  final AnswerOption option;
  final _ChoiceState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, text, letterBg, letterFg) = switch (state) {
      _ChoiceState.open => (Colors.white, Palette.line, Palette.ink, const Color(0xFFF1EDFA), Palette.softInk),
      _ChoiceState.disabled => (Colors.white, Palette.line, Palette.softInk, const Color(0xFFF1EDFA), Palette.softInk),
      _ChoiceState.wrong => (const Color(0xFFFFF1F0), const Color(0xFFFFC2BC), const Color(0xFFB9A9A7), const Color(0xFFFFDCD8), Palette.coralShadow),
      _ChoiceState.right => (const Color(0xFFE8FBF2), Palette.mintDeep, Palette.ink, Palette.mintDeep, Colors.white),
    };
    final status = switch (state) {
      _ChoiceState.wrong => ', not this one',
      _ChoiceState.right => ', correct!',
      _ => '',
    };
    final animate = GameScope.animationsOn(context);
    Widget tile = Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: 4),
        boxShadow: state == _ChoiceState.wrong ? null : kCardShadow,
      ),
      child: Row(children: [
        SizedBox(width: 54, child: Text(option.emoji, textAlign: TextAlign.center, style: const TextStyle(fontSize: 36))),
        const SizedBox(width: 12),
        Expanded(child: Text(option.label, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: text))),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: letterBg, shape: BoxShape.circle),
          child: Text(letter, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: letterFg)),
        ),
      ]),
    );
    if (state == _ChoiceState.wrong && animate) {
      tile = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 450),
        builder: (context, t, child) =>
            Transform.translate(offset: Offset(10 * math.sin(t * 4 * math.pi) * (1 - t), 0), child: child),
        child: tile,
      );
    }
    return Semantics(
      button: true,
      enabled: state == _ChoiceState.open,
      label: '$letter: ${option.label}$status',
      excludeSemantics: true,
      child: GestureDetector(onTap: state == _ChoiceState.open ? onTap : null, child: tile),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({super.key, required this.correct, required this.title, required this.why, this.hint});
  final bool correct;
  final String title, why;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: correct ? const Color(0xFFE8FBF2) : const Color(0xFFFFF6E0),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: correct ? Palette.mint : Palette.sun, width: 4),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExcludeSemantics(child: Text(correct ? '🎉' : '🤔', style: const TextStyle(fontSize: 40))),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(why, style: const TextStyle(fontSize: 20, height: 1.45)),
              if (!correct && hint != null) ...[
                const SizedBox(height: 8),
                Text('💡 $hint',
                    style: const TextStyle(fontSize: 20, height: 1.4, fontWeight: FontWeight.w700, color: Palette.skyDeep)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

class ChapterDoneScreen extends StatelessWidget {
  const ChapterDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final allDone = game.nextChapterIndex == null;
    return Column(children: [
      const Bunny(mood: BunnyMood.cheer),
      Heading('${game.chapter.title} complete! ${game.chapter.emoji}', size: 30),
      _gap,
      SpeechBubble(text: game.chapterDoneText),
      const SizedBox(height: 18),
      BigButton.green(
        key: const Key('go'),
        label: allDone ? 'Go to the picnic! 🧺' : 'Back to the map 🗺️',
        onPressed: game.openMap,
      ),
    ]);
  }
}

class FinaleScreen extends StatelessWidget {
  const FinaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    return Column(children: [
      const ExcludeSemantics(child: Text('🐢🦊🐰🦔🐻', style: TextStyle(fontSize: 46, letterSpacing: 6))),
      const Bunny(mood: BunnyMood.cheer),
      const Heading('Picnic Time!', size: 46, color: Palette.coral),
      _gap,
      SpeechBubble(emoji: '🧺🍋🥕🍓', text: game.finaleText),
      const SizedBox(height: 8),
      ExcludeSemantics(
        child: Text('⭐' * math.min(game.stars, 12), textAlign: TextAlign.center, style: const TextStyle(fontSize: 34)),
      ),
      BigButton(key: const Key('playAgain'), label: 'Play again 🔁', onPressed: game.playAgain),
    ]);
  }
}
