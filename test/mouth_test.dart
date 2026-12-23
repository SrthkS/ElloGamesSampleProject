import 'package:biscuit_picnic/content/narration.dart';
import 'package:biscuit_picnic/services/mouth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<Mouth> shapes(String word) => [for (final m in wordMouths(word)) m.mouth];
  List<Mouth> vowels(String word) => shapes(word)..removeWhere((m) => m == Mouth.soft || m == Mouth.closed);

  test('vowels make their own shape', () {
    expect(vowels('cat'), [Mouth.ah]);
    expect(vowels('ten'), [Mouth.eh]);
    expect(vowels('feet'), [Mouth.ee]);
    expect(vowels('hot'), [Mouth.oh]);
    expect(vowels('spoon'), [Mouth.oo]);
  });

  test('a silent E makes the vowel long and has no shape of its own', () {
    expect(vowels('mile'), [Mouth.ah, Mouth.ee]);
    expect(vowels('cake'), [Mouth.eh, Mouth.ee]);
  });

  test('lips close for M, B and P', () {
    expect(shapes('map').first, Mouth.closed);
    expect(shapes('map').last, Mouth.closed);
  });

  test('lips stay shut long enough to see, on every M, B and P in the game', () {
    var checked = 0;
    for (final line in allNarrationLines()) {
      for (final speed in [50.0, 68.0, 90.0]) {
        final cues = mouthCues(line, estimateCharMs(line, msPerChar: speed));
        for (var i = 0; i + 1 < cues.length; i++) {
          if (cues[i].mouth != Mouth.closed) continue;
          expect(cues[i + 1].ms - cues[i].ms, greaterThanOrEqualTo(45), reason: '"$line" at $speed, cue $i');
          checked++;
        }
      }
    }
    expect(checked, greaterThan(300));
  });

  test('closing the lips leaves room for the vowel between them', () {
    final cues = mouthCues('pop', estimateCharMs('pop'));
    expect([for (final c in cues) c.mouth], [Mouth.closed, Mouth.oh, Mouth.closed, Mouth.rest]);
    expect(cues[2].ms - cues[1].ms, greaterThanOrEqualTo(25));
  });

  test('tricky words and numbers follow their sound, not their spelling', () {
    expect(vowels('two'), [Mouth.oo]);
    expect(vowels('2'), vowels('two'));
    expect(vowels('12'), vowels('twelve'));
  });

  test('cues stay in order and the mouth rests at the end', () {
    const line = "Hooray! Let's measure 12 inches.";
    final cues = mouthCues(line, estimateCharMs(line));
    for (var i = 1; i < cues.length; i++) {
      expect(cues[i].ms, greaterThanOrEqualTo(cues[i - 1].ms));
    }
    expect(cues.last.mouth, Mouth.rest);
    expect(shapeAt(cues, 1 << 30), Mouth.rest);
  });
}
