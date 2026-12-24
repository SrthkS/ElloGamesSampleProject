import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'stage.dart';
import 'theme.dart';
import 'visuals/pictures.dart';
import 'widgets/biscuit.dart';
import 'widgets/confetti.dart';
import 'widgets/scenery.dart';

class BiscuitApp extends StatelessWidget {
  const BiscuitApp({super.key, required this.controller, this.animate = true});

  final GameController controller;

  /// Turned off in tests so every frame settles.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Biscuit's Measuring Picnic",
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: GameScope(controller: controller, animate: animate, child: const GameShell()),
    );
  }
}

/// Every screen has the same layout: the stage on top, Biscuit at the bottom.
class GameShell extends StatefulWidget {
  const GameShell({super.key});

  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    GameController game() => context.getInheritedWidgetOfExactType<GameScope>()!.controller;
    _lifecycle = AppLifecycleListener(onHide: () => game().pause(), onShow: () => game().resume());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final ms = GameScope.animationsOn(context) ? 280 : 0;
    // Taps and spoken answers change what's inside a screen, not its key.
    final screenKey = switch (game.screen) {
      GameScreen.story => 'story-${game.storyPage}',
      GameScreen.lesson || GameScreen.question => 'step-${game.chapterIndex}-${game.stepIndex}',
      _ => game.screen.name,
    };
    final (place, color) = switch (game.screen) {
      GameScreen.title || GameScreen.story || GameScreen.map => (Backdrop.home, kHomeColor),
      GameScreen.finale => (Backdrop.picnic, kPicnicColor),
      _ => (Backdrop.values.byName(game.chapter.id), Color(game.chapter.color)),
    };
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: Scenery(place: place, color: color, fade: Duration(milliseconds: ms * 2))),
        SafeArea(
          bottom: false,
          child: Column(children: [
            const _TopBar(),
            Expanded(
              flex: 57,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: _Square(
                      child: AnimatedSwitcher(
                        duration: Duration(milliseconds: ms),
                        child: KeyedSubtree(key: ValueKey(screenKey), child: const Stage()),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!game.soundOn && game.screen != GameScreen.title) _CaptionBar(game.caption),
            const Expanded(flex: 43, child: _BiscuitRow()),
          ]),
        ),
        Positioned.fill(child: Confetti(burst: game.celebrations)),
      ]),
    );
  }
}

/// Makes the stage square. Where a square would be too small for little
/// fingers, as on a sideways phone, the stage fills the space instead.
class _Square extends StatelessWidget {
  const _Square({required this.child});
  final Widget child;

  static const _smallest = 220.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final side = box.biggest.shortestSide;
        return Center(
          child: SizedBox.fromSize(size: side < _smallest ? box.biggest : Size.square(side), child: child),
        );
      });
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final playing = game.screen != GameScreen.title && game.screen != GameScreen.story;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        // Keeps its space while hidden, but can't be tapped.
        Visibility(
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          // After the picnic the way on is a new story, not the map.
          visible: playing && game.screen != GameScreen.map && game.screen != GameScreen.finale,
          child: RoundButton(key: const Key('mapButton'), label: 'Go to the map', icon: Icons.map_rounded, onTap: game.openMap),
        ),
        Visibility.maintain(
          visible: playing,
          child: Semantics(
            label: '${game.stars} stars',
            excludeSemantics: true,
            child: Row(children: [
              const Icon(Icons.star_rounded, size: 34, color: Colors.white),
              const SizedBox(width: 4),
              Text('${game.stars}', key: const Key('stars'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            ]),
          ),
        ),
        RoundButton(
          key: const Key('soundButton'),
          label: game.soundOn ? 'Turn sound off' : 'Turn sound on',
          icon: game.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          onTap: game.toggleSound,
        ),
      ]),
    );
  }
}

/// The spoken words, only while the sound is off.
class _CaptionBar extends StatelessWidget {
  const _CaptionBar(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 132),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        // Keeps the words easy to read over the scenery.
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .85), borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Semantics(
            liveRegion: true,
            child: Text(
              text,
              key: const Key('caption'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, height: 1.3, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      );
}

/// Biscuit, with one small button on each side.
class _BiscuitRow extends StatelessWidget {
  const _BiscuitRow();

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).controller;
    final onTitle = game.screen == GameScreen.title;
    final Widget? left = game.screen == GameScreen.question && !game.solved
        ? RoundButton(key: const Key('peek'), label: 'Peek at the lesson', icon: Icons.menu_book_rounded, onTap: game.peekAtLesson)
        : game.canGoBack
            ? RoundButton(key: const Key('back'), label: 'Back', icon: Icons.arrow_back_rounded, onTap: game.back)
            : null;
    final Widget? right = game.isListening
        ? const Pulse(child: _Listening())
        : game.canGoNext
            ? RoundButton(key: const Key('next'), label: 'Next', icon: Icons.arrow_forward_rounded, onTap: game.next, filled: true)
            : game.screen == GameScreen.finale
                ? RoundButton(key: const Key('playAgain'), label: 'Start over', icon: Icons.replay_rounded, onTap: game.playAgain)
                : null;
    final edge = 18 + MediaQuery.paddingOf(context).bottom;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Stack(children: [
          Positioned.fill(
            left: 40,
            right: 40,
            child: Semantics(
              button: true,
              label: onTitle ? 'Biscuit the bunny. Tap to play.' : 'Biscuit the bunny. Tap to hear it again.',
              child: GestureDetector(
                key: const Key('biscuit'),
                behavior: HitTestBehavior.opaque,
                onTap: onTitle ? game.start : game.readAgain,
                child: const Biscuit(),
              ),
            ),
          ),
          if (left != null) Positioned(left: 16, bottom: edge, child: left),
          if (right != null) Positioned(right: 16, bottom: edge, child: right),
        ]),
      ),
    );
  }
}

/// Shown while the microphone is on.
class _Listening extends StatelessWidget {
  const _Listening();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Listening',
        child: const CircleAvatar(
          key: Key('listening'),
          radius: 32,
          backgroundColor: Palette.coralShadow,
          child: Icon(Icons.mic_rounded, size: 36, color: Colors.white),
        ),
      );
}

class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.label, required this.icon, required this.onTap, this.filled = false});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: CircleAvatar(
            radius: filled ? 32 : 28,
            backgroundColor: filled ? Palette.ink : Colors.white,
            child: Icon(icon, size: filled ? 36 : 30, color: filled ? Colors.white : Palette.ink),
          ),
        ),
      );
}
