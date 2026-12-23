import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../content/models.dart';
import '../game/game_controller.dart';
import 'map_view.dart';
import 'theme.dart';
import 'visuals/lesson_visuals.dart';
import 'visuals/pictures.dart';

/// The space above Biscuit. Story pictures, lessons, the map, and the three
/// answer boxes all take up exactly this same space, one at a time.
class Stage extends StatelessWidget {
  const Stage({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    return switch (game.screen) {
      GameScreen.title => const _Title(),
      GameScreen.story => switch (game.story[game.storyPage].pic) {
          null => const SizedBox.expand(),
          final pic => StageCard(child: Picture(pic)),
        },
      GameScreen.map => const MapView(),
      GameScreen.chapterIntro => StageCard(child: Picture(game.chapter.toolPic)),
      GameScreen.lesson => const _Lesson(),
      GameScreen.question => const _Answers(),
      GameScreen.chapterDone => const _ChapterDone(),
      GameScreen.finale => const StageCard(child: PicnicScene()),
    };
  }
}

/// A white box filling the stage, with its picture scaled to fit.
class StageCard extends StatelessWidget {
  const StageCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: Palette.card, borderRadius: BorderRadius.circular(kCardRadius)),
        child: FittedBox(child: child),
      );
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text(
              "Biscuit's\nMeasuring\nPicnic",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 58, height: 1.02, fontWeight: FontWeight.w900, letterSpacing: -1),
            ),
            const SizedBox(height: 28),
            Semantics(
              button: true,
              label: 'Play',
              excludeSemantics: true,
              child: GestureDetector(
                key: const Key('start'),
                onTap: GameScope.of(context).controller.start,
                child: const CircleAvatar(
                  radius: 48,
                  backgroundColor: Palette.ink,
                  child: Icon(Icons.play_arrow_rounded, size: 68, color: Colors.white),
                ),
              ),
            ),
          ]),
        ),
      );
}

class _Lesson extends StatelessWidget {
  const _Lesson();

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final slide = game.slide;
    if (slide.taps == 0) return StageCard(child: LessonDiagram(slide.visual));
    final left = slide.taps - game.measured;
    // The whole box is the button, so small hands can't miss.
    return Semantics(
      button: left > 0,
      label: left > 0 ? 'Tap to measure. $left more.' : 'All measured!',
      child: GestureDetector(
        key: const Key('measure'),
        behavior: HitTestBehavior.opaque,
        onTap: game.measureTap,
        child: Stack(children: [
          StageCard(child: LessonDiagram(slide.visual, measured: game.measured)),
          if (left > 0 && !game.talking)
            const Positioned(
              right: 18,
              bottom: 14,
              child: Pulse(child: Icon(Icons.touch_app_rounded, size: 52, color: Palette.coralShadow)),
            ),
        ]),
      ),
    );
  }
}

/// The three answer boxes. They start as one box, where the story was, and
/// slide apart; each fills in as Biscuit says it.
class _Answers extends StatelessWidget {
  const _Answers();

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final animate = GameScope.animationsOn(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey('${game.chapterIndex}-${game.stepIndex}'),
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, t, _) => LayoutBuilder(builder: (context, box) {
        final sideways = box.maxWidth > box.maxHeight * 1.5;
        return Flex(
          direction: sideways ? Axis.horizontal : Axis.vertical,
          children: [
            for (var i = 0; i < game.options.length; i++) ...[
              if (i > 0) SizedBox.square(dimension: math.max(0, 14 * t)),
              Expanded(
                child: _AnswerBox(
                  index: i,
                  corners: BorderRadius.vertical(
                    top: Radius.circular(i == 0 || sideways ? kCardRadius : kCardRadius * t.clamp(0, 1)),
                    bottom: Radius.circular(
                        i == game.options.length - 1 || sideways ? kCardRadius : kCardRadius * t.clamp(0, 1)),
                  ),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _AnswerBox extends StatelessWidget {
  const _AnswerBox({required this.index, required this.corners});
  final int index;
  final BorderRadius corners;

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final option = game.options[index];
    final wrong = game.wrongPicks.contains(option);
    final right = game.solved && option.correct;
    final faded = wrong || (game.solved && !right);
    final speaking = game.spokenOption == index;
    final shown = index < game.revealed;
    final ms = GameScope.animationsOn(context) ? 260 : 0;
    final style = TextStyle(
      fontSize: option.pic == null ? 72 : 34,
      height: 1,
      fontWeight: FontWeight.w900,
      color: right ? Palette.mintShadow : Palette.ink,
    );

    return Semantics(
      button: true,
      enabled: !faded && !right,
      label: '${option.label}${wrong ? ', not this one' : right ? ', correct!' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('choice-$index'),
        behavior: HitTestBehavior.opaque,
        onTap: () => game.choose(option),
        child: AnimatedScale(
          scale: speaking || right ? 1.04 : 1,
          duration: Duration(milliseconds: ms),
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: faded ? .35 : 1,
            duration: Duration(milliseconds: ms),
            child: AnimatedContainer(
              duration: Duration(milliseconds: ms),
              width: double.infinity,
              height: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: right ? const Color(0xFFDDF8EA) : Palette.card,
                borderRadius: corners,
                border: Border.all(
                  width: 6,
                  color: right ? Palette.mintDeep : (speaking ? Palette.ink : Palette.card),
                ),
              ),
              child: AnimatedScale(
                scale: shown ? 1 : 0,
                duration: Duration(milliseconds: ms),
                curve: Curves.easeOutBack,
                child: FittedBox(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (option.pic case final pic?) ...[
                      SizedBox.square(dimension: 92, child: Picture(pic)),
                      const SizedBox(width: 18),
                    ],
                    Text(option.caption, style: style),
                    if (right) const Icon(Icons.check_rounded, size: 56, color: Palette.mintDeep),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChapterDone extends StatelessWidget {
  const _ChapterDone();

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    return StageCard(
      child: SizedBox(
        width: 260,
        height: 250,
        child: TweenAnimationBuilder<double>(
          // The tool drops into the bag.
          tween: Tween(begin: GameScope.animationsOn(context) ? 0 : 1, end: 1),
          duration: const Duration(milliseconds: 1100),
          curve: const Interval(.35, 1, curve: Curves.easeInCubic),
          builder: (context, t, _) => Stack(alignment: Alignment.topCenter, children: [
            Positioned(
              top: 4 + 74 * t,
              child: Transform.scale(
                scale: 1 - .45 * t,
                child: SizedBox.square(dimension: 96, child: Picture(game.chapter.toolPic)),
              ),
            ),
            const Positioned(top: 62, child: SizedBox.square(dimension: 140, child: Picture(Pic.bag))),
            Positioned(
              bottom: 0,
              child: Row(children: [
                for (final _ in game.chapter.questions) const Icon(Icons.star_rounded, size: 46, color: Palette.sun),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Gently grows and shrinks its child to say "tap here".
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});
  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!GameScope.animationsOn(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: Tween(begin: 1.0, end: 1.14).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)), child: widget.child);
}
