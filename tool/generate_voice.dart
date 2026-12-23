/// Records every line in the game with ElevenLabs into assets/voice/.
///
///   ELEVENLABS_API_KEY=... dart run tool/generate_voice.dart --voice VOICE_ID
///
/// Only new or changed lines are recorded, so it is safe to run again after
/// editing the content, or if it stops halfway.
///
///   --list-voices   show the voices your account can use
///   --dry-run       show how many lines and characters need recording
///   --no-timing     carry on even if the model gives no lip-sync timing
///   --model ID      speech model (default: eleven_v4)
///
/// The key is only used here. It is never saved or shipped with the app.
library;

import 'dart:convert';
import 'dart:io';

import 'package:biscuit_picnic/content/narration.dart';

const _api = 'https://api.elevenlabs.io';
const _parallel = 2; // The free plan's limit.
final _dir = Directory('assets/voice');
final _manifest = File('${_dir.path}/manifest.json');

/// When each character of each clip is spoken, for Biscuit's lip-sync.
final _timings = File('${_dir.path}/timings.json');
final _http = HttpClient()..connectionTimeout = const Duration(seconds: 20);

Future<void> main(List<String> args) async {
  try {
    await _run(args);
  } on _Failure catch (e) {
    stderr.writeln(e.message);
    exitCode = 1;
  } finally {
    _http.close(force: true);
  }
}

Future<void> _run(List<String> args) async {
  String? option(String name) {
    final i = args.indexOf(name);
    return i == -1 || i + 1 >= args.length ? null : args[i + 1];
  }

  final key = (Platform.environment['ELEVENLABS_API_KEY'] ?? '').trim();
  if (args.contains('--list-voices')) return _listVoices(_need(key));

  final old = _manifest.existsSync() ? jsonDecode(_manifest.readAsStringSync()) as Map<String, dynamic> : const {};
  final oldClips = ((old['clips'] ?? const {}) as Map).cast<String, String>();
  final voice = option('--voice') ?? old['voice'] as String?;
  final model = option('--model') ?? old['model'] as String? ?? 'eleven_v4';

  final lines = allNarrationLines();
  final oldTimings = _timings.existsSync() ? jsonDecode(_timings.readAsStringSync()) as Map<String, dynamic> : const {};
  final sameVoice = voice == old['voice'] && model == old['model'];
  final clips = {
    if (sameVoice)
      for (final line in lines)
        if (oldClips[line] case final file? when File('${_dir.path}/$file').existsSync()) line: file,
  };
  final timings = {
    for (final file in clips.values)
      file: ?oldTimings[file],
  };
  final todo = [for (final line in lines) if (!clips.containsKey(line)) line];
  final characters = todo.fold(0, (sum, line) => sum + line.length);
  stdout.writeln('${lines.length} lines; ${todo.length} to record ($characters characters).');
  if (args.contains('--dry-run')) return;

  _need(key);
  if (voice == null) throw _Failure('Choose a voice with --voice <id>. See --list-voices.');
  _dir.createSync(recursive: true);

  void save() {
    final sorted = {for (final line in lines) line: ?clips[line]};
    _manifest.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'voice': voice, 'model': model, 'clips': sorted})}\n',
    );
    _timings.writeAsStringSync('${jsonEncode(timings)}\n');
  }

  var next = 0;
  var done = 0;
  Future<void> worker() async {
    while (next < todo.length) {
      final line = todo[next++];
      final (audio, timing) = await _record(key, voice, model, line);
      final file = _fileName('$voice/$model', line);
      File('${_dir.path}/$file').writeAsBytesSync(audio);
      clips[line] = file;
      if (timing != null) timings[file] = timing;
      save();
      // Recording costs credits, so stop early instead of finding out at the
      // end that this model can't provide lip-sync timing.
      if (timing == null && !args.contains('--no-timing')) {
        next = todo.length;
        throw _Failure('"$line" came back without timing, so I stopped. Try another --model, '
            'or add --no-timing to accept estimated mouth movement.');
      }
      if (++done % 20 == 0 || done == todo.length) stdout.writeln('Recorded $done of ${todo.length}');
    }
  }

  // One line alone first, so a problem costs one line and not the whole script.
  if (todo.isNotEmpty) {
    final rest = todo.sublist(1);
    todo.length = 1;
    await worker();
    todo.addAll(rest);
  }
  await Future.wait([for (var i = 0; i < _parallel; i++) worker()]);
  save();

  // Remove this tool's own recordings that are no longer used.
  for (final file in oldClips.values.toSet().difference(clips.values.toSet())) {
    final f = File('${_dir.path}/$file');
    if (f.existsSync()) f.deleteSync();
  }
}

String _need(String key) => key.isEmpty ? throw _Failure('Set ELEVENLABS_API_KEY first.') : key;

/// Returns the audio, and its timing if the model provides any.
Future<(List<int>, Map<String, Object>?)> _record(String key, String voice, String model, String text) async {
  for (var attempt = 1;; attempt++) {
    final (status, body) = await _send(
      'POST',
      '/v1/text-to-speech/$voice/with-timestamps?output_format=mp3_44100_64',
      key,
      {'text': text, 'model_id': model},
    );
    if (status == 200 && body.isNotEmpty) {
      final json = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
      return (base64Decode(json['audio_base64'] as String), _timing(json['alignment']));
    }
    final retry = status == 429 || status >= 500;
    if (!retry || attempt == 5) {
      throw _Failure('ElevenLabs error $status on "$text":\n${utf8.decode(body, allowMalformed: true)}');
    }
    await Future<void>.delayed(Duration(seconds: 2 * attempt));
  }
}

Map<String, Object>? _timing(Object? alignment) {
  if (alignment is! Map) return null;
  final starts = alignment['character_start_times_seconds'] as List;
  if (starts.isEmpty) return null;
  return {
    'text': (alignment['characters'] as List).join(),
    'ms': [for (final s in starts) ((s as num) * 1000).round()],
  };
}

Future<void> _listVoices(String key) async {
  final (status, body) = await _send('GET', '/v2/voices?page_size=100', key);
  final text = utf8.decode(body, allowMalformed: true);
  if (status != 200) throw _Failure('ElevenLabs error $status:\n$text');
  for (final v in (jsonDecode(text) as Map)['voices'] as List) {
    stdout.writeln('${v['voice_id']}  ${v['name']}  [${v['category']}] ${v['labels']}\n    ${v['description'] ?? ''}');
  }
}

Future<(int, List<int>)> _send(String method, String path, String key, [Object? json]) async {
  final request = await _http.openUrl(method, Uri.parse('$_api$path'));
  request.headers.set('xi-api-key', key);
  if (json != null) {
    request.headers.contentType = ContentType.json;
    request.add(utf8.encode(jsonEncode(json)));
  }
  final response = await request.close().timeout(const Duration(seconds: 90));
  return (response.statusCode, await response.expand((chunk) => chunk).toList());
}

/// A readable, stable name, e.g. "yay_1a2b3c4d.mp3" (FNV-1a hash).
String _fileName(String voice, String line) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode('$voice/$line')) {
    hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
  }
  final words = line.toLowerCase().replaceAll("'", '').replaceAll(RegExp('[^a-z0-9]+'), '_');
  final slug = words.substring(0, words.length.clamp(0, 32)).replaceAll(RegExp(r'^_+|_+$'), '');
  return '${slug}_${hash.toRadixString(16).padLeft(8, '0')}.mp3';
}

class _Failure implements Exception {
  _Failure(this.message);
  final String message;
}
