import 'package:flutter_test/flutter_test.dart';
import 'package:mood_tracker/domain/mood.dart';
import 'package:mood_tracker/domain/mood_entry.dart';

void main() {
  group('MoodEntry', () {
    test('JSON round-trip preserves mood and timestamp', () {
      final entry = MoodEntry(
        mood: Mood.happy,
        loggedAt: DateTime.utc(2026, 5, 14, 9, 30, 12),
      );
      final restored = MoodEntry.fromJson(entry.toJson());
      expect(restored, equals(entry));
    });

    test('equality holds for identical fields', () {
      final at = DateTime.utc(2026, 5, 14);
      expect(
        MoodEntry(mood: Mood.sad, loggedAt: at),
        equals(MoodEntry(mood: Mood.sad, loggedAt: at)),
      );
    });

    test('different moods at the same time are not equal', () {
      final at = DateTime.utc(2026, 5, 14);
      expect(
        MoodEntry(mood: Mood.happy, loggedAt: at) ==
            MoodEntry(mood: Mood.sad, loggedAt: at),
        isFalse,
      );
    });
  });
}
