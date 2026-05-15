import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/mood_entry.dart';
import 'prefs_provider.dart';

class MoodRepository {
  MoodRepository(this._prefs);

  static const _storageKey = 'mood_entries_v1';

  final SharedPreferencesAsync _prefs;

  Future<List<MoodEntry>> load() async {
    final raw = await _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .cast<Map<String, Object?>>()
        .map(MoodEntry.fromJson)
        .toList(growable: false);
  }

  Future<void> save(List<MoodEntry> entries) async {
    final payload = jsonEncode(entries.map((e) => e.toJson()).toList());
    await _prefs.setString(_storageKey, payload);
  }

  Future<void> clear() => _prefs.remove(_storageKey);
}

final moodRepositoryProvider = Provider<MoodRepository>(
  (ref) => MoodRepository(ref.watch(sharedPreferencesProvider)),
);
