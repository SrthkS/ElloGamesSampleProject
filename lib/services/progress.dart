import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// What is remembered between plays. It stays on the device.
class Progress {
  const Progress({this.completed = const {}, this.earned = const {}, this.steps = const {}});

  /// Ids of finished stops.
  final Set<String> completed;

  /// Questions answered, one star each, e.g. "distance-2".
  final Set<String> earned;

  /// How far into each unfinished stop the child got.
  final Map<String, int> steps;

  String encode() => jsonEncode({'completed': [...completed], 'earned': [...earned], 'steps': steps});

  static Progress decode(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return Progress(
      completed: (json['completed'] as List).cast<String>().toSet(),
      earned: (json['earned'] as List).cast<String>().toSet(),
      steps: (json['steps'] as Map).cast<String, int>(),
    );
  }
}

abstract class ProgressStore {
  Future<Progress> load();
  Future<void> save(Progress progress);
}

class DeviceProgressStore implements ProgressStore {
  static const _key = 'progress';
  final _prefs = SharedPreferencesAsync();

  @override
  Future<Progress> load() async {
    try {
      final text = await _prefs.getString(_key);
      return text == null ? const Progress() : Progress.decode(text);
    } catch (_) {
      return const Progress(); // Unreadable: start fresh rather than crash.
    }
  }

  @override
  Future<void> save(Progress progress) async {
    try {
      await _prefs.setString(_key, progress.encode());
    } catch (_) {
      // Losing a save must not interrupt the game.
    }
  }
}
