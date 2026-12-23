/// Works out which shape Biscuit's mouth makes at each moment of a line.
library;

import 'dart:math';

import '../content/numbers.dart';

/// Mouth shapes. The vowels are what a child notices; [closed] is for M, B
/// and P, and [soft] covers the other consonants.
enum Mouth { rest, closed, soft, ah, eh, ee, oh, oo }

typedef MouthCue = ({int ms, Mouth mouth});

/// Common words that aren't said the way they are spelled.
const _respell = {
  'one': 'wun', 'once': 'wuns', 'two': 'too', 'to': 'too', 'do': 'doo', 'who': 'hoo', 'you': 'yoo', 'your': 'yor', //
  "you're": 'yor', "you'd": 'yood', 'the': 'thu', 'of': 'uv', 'are': 'ar', 'have': 'hav', 'some': 'sum', 'come': 'cum',
  'something': 'sumthing', 'said': 'sed', 'friend': 'frend', 'friends': 'frends', 'they': 'thay', 'their': 'thair',
  "they'd": 'thayd', 'there': 'thair', 'where': 'wair', 'biscuit': 'biskit', "biscuit's": 'biskits', 'juice': 'joos',
  'great': 'grate', 'measure': 'mezhur', 'measures': 'mezhurs', 'measuring': 'mezhuring', 'weather': 'wethur',
  'ready': 'redy', 'sweater': 'swetur', 'learn': 'lurn', 'fahrenheit': 'fairunhite', 'eight': 'ate', 'four': 'for',
  'pour': 'por', 'poured': 'pord', 'pouring': 'poring', 'was': 'wuz', 'what': 'wut', 'want': 'wont', 'my': 'mie',
  "i'm": 'ime', 'i': 'ie', "i'll": 'ile', 'warm': 'worm', 'live': 'liv', 'lived': 'livd', 'lives': 'livs', 'give': 'giv',
  'another': 'unuthur', 'other': 'uthur', 'water': 'wotur', 'whole': 'hole', 'would': 'wood', 'could': 'cood',
  'should': 'shood', 'put': 'poot', 'through': 'throo', 'enough': 'enuf', 'minutes': 'minits', 'hop': 'hop',
};

/// Letter groups, longest first, and the shapes they make.
const _groups = <String, List<Mouth>>{
  'eigh': [Mouth.eh, Mouth.ee], 'tion': [Mouth.soft, Mouth.eh], 'igh': [Mouth.ah, Mouth.ee], //
  'ee': [Mouth.ee], 'ea': [Mouth.ee], 'ey': [Mouth.ee], 'ai': [Mouth.eh, Mouth.ee], 'ay': [Mouth.eh, Mouth.ee],
  'oa': [Mouth.oh, Mouth.oo], 'oo': [Mouth.oo], 'ew': [Mouth.oo], 'ue': [Mouth.oo], 'ui': [Mouth.oo],
  'ou': [Mouth.ah, Mouth.oo], 'ow': [Mouth.ah, Mouth.oo], 'oi': [Mouth.oh, Mouth.ee], 'oy': [Mouth.oh, Mouth.ee],
  'au': [Mouth.oh], 'aw': [Mouth.oh], 'ar': [Mouth.ah], 'or': [Mouth.oh], 'er': [Mouth.eh], 'ir': [Mouth.eh],
  'ur': [Mouth.eh], 'ie': [Mouth.ah, Mouth.ee],
};

const _single = {
  'a': Mouth.ah, 'e': Mouth.eh, 'i': Mouth.ee, 'o': Mouth.oh, 'u': Mouth.eh, //
  'm': Mouth.closed, 'b': Mouth.closed, 'p': Mouth.closed, 'w': Mouth.oo,
};

/// How a long vowel sounds when a silent E follows, as in "mile".
const _long = {
  'a': [Mouth.eh, Mouth.ee],
  'e': [Mouth.ee],
  'i': [Mouth.ah, Mouth.ee],
  'o': [Mouth.oh, Mouth.oo],
  'u': [Mouth.oo],
};

final _vowel = RegExp('[aeiou]');
final _silentE = RegExp(r'^[^aeiouywr]e[sd]?$');

/// The shapes for one word, each with its place in the word from 0 to 1.
List<({double at, Mouth mouth})> wordMouths(String word) {
  var w = word.toLowerCase();
  final number = int.tryParse(w);
  if (number != null && number < 200) {
    final parts = numberWords(number).split(' ');
    return [
      for (var i = 0; i < parts.length; i++)
        for (final m in wordMouths(parts[i])) (at: (i + m.at) / parts.length, mouth: m.mouth),
    ];
  }
  w = (_respell[w] ?? w).replaceAll("'", '');

  final out = <({double at, Mouth mouth})>[];
  void add(int i, int length, List<Mouth> shapes) {
    for (var k = 0; k < shapes.length; k++) {
      final at = (i + length * k / shapes.length) / w.length;
      if (out.isEmpty || out.last.mouth != shapes[k]) out.add((at: at, mouth: shapes[k]));
    }
  }

  for (var i = 0; i < w.length;) {
    final rest = w.substring(i);
    final letter = w[i];
    final seenVowel = _vowel.hasMatch(w.substring(0, i));
    if (_long.containsKey(letter) && _silentE.hasMatch(rest.substring(1))) {
      add(i, rest.length, _long[letter]!);
      break;
    }
    if (letter == 'e' && rest.length == 1 && seenVowel) break; // Silent.
    final group = [for (final n in [4, 3, 2]) if (rest.length >= n) rest.substring(0, n)]
        .where(_groups.containsKey)
        .firstOrNull;
    if (group != null) {
      // "Yellow", "below": OW at the end of a longer word is a long O.
      add(i, group.length, group == 'ow' && rest.length == 2 && seenVowel ? _long['o']! : _groups[group]!);
      i += group.length;
      continue;
    }
    if (letter == 'y' && i > 0) {
      add(i, 1, rest.length == 1 && !seenVowel ? _long['i']! : const [Mouth.ee]);
    } else if ('eo'.contains(letter) && rest.length == 1) {
      add(i, 1, _long[letter]!); // "Me", "go".
    } else {
      add(i, 1, [_single[letter] ?? Mouth.soft]);
    }
    i++;
  }
  return out;
}

/// A guess at when each character is spoken, for voices without timing data.
List<int> estimateCharMs(String text, {double msPerChar = 68}) {
  var t = 0.0;
  return [
    for (var i = 0; i < text.length; i++)
      () {
        final now = t.round();
        t += switch (text[i]) { '.' || '!' || '?' => 380, ',' || ':' => 220, ' ' => msPerChar * .6, _ => msPerChar };
        return now;
      }(),
  ];
}

final _word = RegExp(r"[A-Za-z0-9']+");

/// The mouth shapes for a line, given when each character starts.
List<MouthCue> mouthCues(String text, List<int> charMs) {
  int at(double index) => charMs[index.floor().clamp(0, charMs.length - 1)];
  final cues = <MouthCue>[];
  for (final m in _word.allMatches(text)) {
    final length = m.end - m.start;
    for (final shape in wordMouths(m[0]!)) {
      cues.add((ms: at(m.start + shape.at * length), mouth: shape.mouth));
    }
    // Rest at punctuation; between words the mouth keeps moving.
    if (m.end >= text.length || text[m.end] != ' ') cues.add((ms: at(m.end.toDouble()), mouth: Mouth.rest));
  }
  return _holdLips(cues);
}

/// How long the lips stay shut for M, B and P, and how early they get there.
const _lipHoldMs = 85, _lipLeadMs = 25;

/// M, B and P are so short that the lips would never be seen to meet, so this
/// shuts them a little early and holds them, without swallowing the vowels.
List<MouthCue> _holdLips(List<MouthCue> cues) {
  int between(int a, int b) => (cues[a].ms + cues[b].ms) ~/ 2;
  final out = <MouthCue>[];
  for (var i = 0; i < cues.length; i++) {
    var ms = cues[i].ms;
    if (cues[i].mouth == Mouth.closed) {
      ms = max(ms - _lipLeadMs, i == 0 ? 0 : between(i - 1, i));
    } else if (i > 0 && cues[i - 1].mouth == Mouth.closed) {
      final held = out.last.ms + _lipHoldMs;
      ms = max(ms, i + 1 < cues.length ? min(held, between(i, i + 1)) : held);
    }
    out.add((ms: out.isEmpty ? ms : max(ms, out.last.ms), mouth: cues[i].mouth));
  }
  return out;
}

/// Follows one line as it is spoken and says what shape the mouth is in now.
class MouthTrack {
  final _clock = Stopwatch();
  List<int> _charMs = const [];
  List<MouthCue> _cues = const [];
  int _offset = 0;

  /// [charMs] is exact timing from the recording; without it, timing is
  /// estimated and can be corrected with [syncTo].
  void start(String text, {List<int>? charMs}) {
    _charMs = charMs != null && charMs.length == text.length ? charMs : estimateCharMs(text);
    _cues = text.isEmpty ? const [] : mouthCues(text, _charMs);
    _offset = 0;
    _clock
      ..reset()
      ..start();
  }

  /// The voice has just reached this character.
  void syncTo(int index) {
    if (index >= 0 && index < _charMs.length) _offset = _charMs[index] - _clock.elapsedMilliseconds;
  }

  void stop() {
    _cues = const [];
    _clock.stop();
  }

  Mouth get now => shapeAt(_cues, _clock.elapsedMilliseconds + _offset);
}

Mouth shapeAt(List<MouthCue> cues, int ms) {
  var shape = Mouth.rest;
  for (final cue in cues) {
    if (cue.ms > ms) break;
    shape = cue.mouth;
  }
  return shape;
}
