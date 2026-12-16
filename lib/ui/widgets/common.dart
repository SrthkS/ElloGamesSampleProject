import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Splits text on `**` markers into normal and bold spans.
List<TextSpan> boldSpans(String text, {Color boldColor = Palette.skyDeep}) {
  final parts = text.split('**');
  return [
    for (var i = 0; i < parts.length; i++)
      if (parts[i].isNotEmpty)
        TextSpan(
          text: parts[i],
          style: i.isOdd ? TextStyle(fontWeight: FontWeight.w800, color: boldColor) : null,
        ),
  ];
}

class BoldText extends StatelessWidget {
  const BoldText(this.text, {super.key, this.style, this.textAlign = TextAlign.center});
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: boldSpans(text)),
        textAlign: textAlign,
        style: style,
      );
}

/// Big, chunky pill button with a "pressable" bottom edge.
class BigButton extends StatefulWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = Palette.coral,
    this.shadow = Palette.coralShadow,
    this.textColor = Colors.white,
  });

  const BigButton.blue({Key? key, required String label, required VoidCallback onPressed})
      : this(key: key, label: label, onPressed: onPressed, color: Palette.skyDeep, shadow: Palette.skyShadow);
  const BigButton.green({Key? key, required String label, required VoidCallback onPressed})
      : this(key: key, label: label, onPressed: onPressed, color: Palette.mintDeep, shadow: Palette.mintShadow);
  const BigButton.ghost({Key? key, required String label, required VoidCallback onPressed})
      : this(
          key: key,
          label: label,
          onPressed: onPressed,
          color: Colors.white,
          shadow: const Color(0xFFD8D2EA),
          textColor: Palette.ink,
        );

  final String label;
  final VoidCallback onPressed;
  final Color color;
  final Color shadow;
  final Color textColor;

  @override
  State<BigButton> createState() => _BigButtonState();
}

class _BigButtonState extends State<BigButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final depth = _down ? 2.0 : 7.0;
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          margin: EdgeInsets.only(top: 7 - depth),
          constraints: const BoxConstraints(minWidth: 150, minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [BoxShadow(color: widget.shadow, offset: Offset(0, depth))],
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: widget.textColor),
          ),
        ),
      ),
    );
  }
}

/// White rounded card, used for speech bubbles and lesson pictures.
class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Palette.card,
          borderRadius: BorderRadius.circular(28),
          boxShadow: kCardShadow,
        ),
        child: child,
      );
}

/// Story text in a bubble, with an optional row of emoji above it.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.text, this.emoji});
  final String text;
  final String? emoji;

  @override
  Widget build(BuildContext context) => SoftCard(
        child: Column(
          children: [
            if (emoji != null) ...[
              ExcludeSemantics(child: Text(emoji!, style: const TextStyle(fontSize: 56))),
              const SizedBox(height: 8),
            ],
            BoldText(text, style: const TextStyle(fontSize: 22, height: 1.45)),
          ],
        ),
      );
}

class ReadAgainButton extends StatelessWidget {
  const ReadAgainButton({super.key, required this.onPressed, this.label = '🔁 Read it again'});
  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: Palette.skyDeep, minimumSize: const Size(48, 48)),
        child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      );
}

class Dots extends StatelessWidget {
  const Dots({super.key, required this.count, required this.active});
  final int count;
  final int active;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == active ? Palette.coral : const Color(0xFFD8D2EA),
                ),
              ),
          ],
        ),
      );
}

class PlaceLabel extends StatelessWidget {
  const PlaceLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Palette.softInk, letterSpacing: .5),
      );
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.size = 32, this.color = Palette.ink});
  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: color, height: 1.1),
      );
}
