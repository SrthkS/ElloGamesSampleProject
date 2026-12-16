import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'screens/screens.dart';
import 'theme.dart';
import 'widgets/confetti.dart';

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

class GameShell extends StatelessWidget {
  const GameShell({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = GameScope.of(context);
    final game = scope.controller;
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        final screenKey = '${game.screen}-${game.storyPage}-${game.chapterIndex}-${game.lessonIndex}-${game.questionIndex}';
        return Scaffold(
          body: Stack(children: [
            const Positioned.fill(child: _Background()),
            SafeArea(
              child: Column(children: [
                _TopBar(game: game),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: Duration(milliseconds: GameScope.animationsOn(context) ? 300 : 0),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(anim),
                        child: child,
                      ),
                    ),
                    child: SingleChildScrollView(
                      key: ValueKey(screenKey),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: _screenFor(game.screen),
                        ),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
            Positioned.fill(child: Confetti(burst: game.celebrations)),
          ]),
        );
      },
    );
  }

  Widget _screenFor(GameScreen s) => switch (s) {
        GameScreen.title => const TitleScreen(),
        GameScreen.story => const StoryScreen(),
        GameScreen.map => const MapScreen(),
        GameScreen.chapterIntro => const ChapterIntroScreen(),
        GameScreen.lesson => const LessonScreen(),
        GameScreen.question => const QuestionScreen(),
        GameScreen.chapterDone => const ChapterDoneScreen(),
        GameScreen.finale => const FinaleScreen(),
      };
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.game});
  final GameController game;

  @override
  Widget build(BuildContext context) {
    final showMap = game.screen != GameScreen.title && game.screen != GameScreen.story;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(children: [
        Visibility.maintain(
          visible: showMap,
          child: _RoundButton(key: const Key('mapButton'), label: 'Go to the map', icon: '🗺️', onTap: game.openMap),
        ),
        const Spacer(),
        Semantics(
          label: '${game.stars} stars',
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: kCardShadow),
            child: Text('⭐ ${game.stars}', key: const Key('stars'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ),
        ),
        const Spacer(),
        _RoundButton(
          key: const Key('soundButton'),
          label: game.soundOn ? 'Turn read-aloud off' : 'Turn read-aloud on',
          icon: game.soundOn ? '🔊' : '🔇',
          onTap: game.toggleSound,
        ),
      ]),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({super.key, required this.label, required this.icon, required this.onTap});
  final String label, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: kCardShadow),
            child: Text(icon, style: const TextStyle(fontSize: 26)),
          ),
        ),
      );
}

/// Sky, soft gradient, and two rolling hills.
class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final h = box.maxHeight;
      return Stack(children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFD6EFFF), Color(0xFFEEF8FF), Palette.cream],
            ),
          ),
        ),
        Positioned(
          left: -box.maxWidth * 0.2,
          bottom: -h * 0.12,
          width: box.maxWidth * 0.85,
          height: h * 0.34,
          child: const DecoratedBox(decoration: BoxDecoration(color: Color(0xFFC6EDD2), shape: BoxShape.circle)),
        ),
        Positioned(
          right: -box.maxWidth * 0.25,
          bottom: -h * 0.14,
          width: box.maxWidth * 0.9,
          height: h * 0.3,
          child: const DecoratedBox(decoration: BoxDecoration(color: Color(0xFFB2E4C2), shape: BoxShape.circle)),
        ),
      ]);
    });
  }
}
