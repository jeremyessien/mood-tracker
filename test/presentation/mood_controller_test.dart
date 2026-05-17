import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_tracker/data/mood_repository.dart';
import 'package:mood_tracker/domain/mood.dart';
import 'package:mood_tracker/domain/mood_entry.dart';
import 'package:mood_tracker/presentation/controllers/mood_controller.dart';

class _FakeMoodRepository implements MoodRepository {
  _FakeMoodRepository([List<MoodEntry> initial = const []])
    : entries = List.of(initial);

  List<MoodEntry> entries;

  @override
  Future<List<MoodEntry>> load() async => List.of(entries);

  @override
  Future<void> save(List<MoodEntry> next) async {
    entries = List.of(next);
  }

  @override
  Future<void> clear() async {
    entries = const [];
  }
}

ProviderContainer _containerWith(MoodRepository repo) {
  final container = ProviderContainer(
    overrides: [moodRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  return container;
}

List<MoodEntry> _entries(ProviderContainer container) =>
    container.read(moodControllerProvider).requireValue;

void main() {
  group('MoodController', () {
    test('builds from repository in descending order', () async {
      final older = MoodEntry(
        mood: Mood.sad,
        loggedAt: DateTime.utc(2026, 5, 10),
      );
      final newer = MoodEntry(
        mood: Mood.happy,
        loggedAt: DateTime.utc(2026, 5, 14),
      );
      final container = _containerWith(_FakeMoodRepository([older, newer]));

      final entries = await container.read(moodControllerProvider.future);

      expect(entries, [newer, older]);
    });

    test('log prepends a new entry and persists', () async {
      final repo = _FakeMoodRepository();
      final container = _containerWith(repo);
      await container.read(moodControllerProvider.future);

      await container
          .read(moodControllerProvider.notifier)
          .log(Mood.amazing, at: DateTime.utc(2026, 5, 15));

      expect(_entries(container).single.mood, Mood.amazing);
      expect(repo.entries.single.mood, Mood.amazing);
    });

    test('log keeps the list sorted with the newest first', () async {
      final repo = _FakeMoodRepository([
        MoodEntry(mood: Mood.neutral, loggedAt: DateTime.utc(2026, 5, 12)),
      ]);
      final container = _containerWith(repo);
      await container.read(moodControllerProvider.future);

      await container
          .read(moodControllerProvider.notifier)
          .log(Mood.awful, at: DateTime.utc(2026, 5, 10));
      await container
          .read(moodControllerProvider.notifier)
          .log(Mood.happy, at: DateTime.utc(2026, 5, 16));

      final moods = [for (final e in _entries(container)) e.mood];
      expect(moods, [Mood.happy, Mood.neutral, Mood.awful]);
    });

    test('clear empties state and persistence', () async {
      final repo = _FakeMoodRepository([
        MoodEntry(mood: Mood.happy, loggedAt: DateTime.utc(2026, 5, 10)),
      ]);
      final container = _containerWith(repo);
      await container.read(moodControllerProvider.future);

      await container.read(moodControllerProvider.notifier).clear();

      expect(_entries(container), isEmpty);
      expect(repo.entries, isEmpty);
    });
  });
}
