import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mood_repository.dart';
import '../../domain/mood.dart';
import '../../domain/mood_entry.dart';

class MoodController extends AsyncNotifier<List<MoodEntry>> {
  @override
  Future<List<MoodEntry>> build() async {
    final entries = await ref.read(moodRepositoryProvider).load();
    return _sortedDescending(entries);
  }

  Future<void> log(Mood mood, {DateTime? at}) async {
    final entry = MoodEntry(mood: mood, loggedAt: at ?? DateTime.now());
    final current = switch (state) {
      AsyncData(:final value) => value,
      _ => const <MoodEntry>[],
    };
    final next = _sortedDescending([entry, ...current]);
    state = AsyncData(next);
    await ref.read(moodRepositoryProvider).save(next);
  }

  Future<void> clear() async {
    state = const AsyncData([]);
    await ref.read(moodRepositoryProvider).clear();
  }

  static List<MoodEntry> _sortedDescending(List<MoodEntry> entries) {
    final sorted = [...entries]
      ..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    return List.unmodifiable(sorted);
  }
}

final moodControllerProvider =
    AsyncNotifierProvider<MoodController, List<MoodEntry>>(MoodController.new);
