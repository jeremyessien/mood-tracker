import 'package:flutter/foundation.dart';

import 'mood.dart';

@immutable
final class MoodEntry {
  const MoodEntry({required this.mood, required this.loggedAt});

  factory MoodEntry.fromJson(Map<String, Object?> json) => MoodEntry(
    mood: Mood.values.byName(json['mood']! as String),
    loggedAt: DateTime.parse(json['loggedAt']! as String),
  );

  final Mood mood;
  final DateTime loggedAt;

  Map<String, Object?> toJson() => {
    'mood': mood.name,
    'loggedAt': loggedAt.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MoodEntry &&
          runtimeType == other.runtimeType &&
          mood == other.mood &&
          loggedAt == other.loggedAt;

  @override
  int get hashCode => Object.hash(mood, loggedAt);

  @override
  String toString() => 'MoodEntry(${mood.name}, $loggedAt)';
}
