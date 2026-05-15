import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/mood_entry.dart';
import '../controllers/mood_controller.dart';
import 'mood_face.dart';

const _timelineLimit = 7;

class MoodTimeline extends ConsumerWidget {
  const MoodTimeline({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(moodControllerProvider);
    return switch (entriesAsync) {
      AsyncData(:final value) when value.isEmpty => const _EmptyTimeline(),
      AsyncData(:final value) => _LoadedTimeline(
        entries: value.take(_timelineLimit).toList(),
      ),
      AsyncError(:final error) => _TimelineError(error: error),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _LoadedTimeline extends StatelessWidget {
  const _LoadedTimeline({required this.entries});

  final List<MoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) => _TimelineCard(entry: entries[index]),
    );
  }
}

class _TimelineCard extends StatefulWidget {
  const _TimelineCard({required this.entry});

  final MoodEntry entry;

  @override
  State<_TimelineCard> createState() => _TimelineCardState();
}

class _TimelineCardState extends State<_TimelineCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    duration: const Duration(milliseconds: 700),
    vsync: this,
  );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _replay() => _animation.forward(from: 0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mood = widget.entry.mood;
    return GestureDetector(
      onTap: _replay,
      child: Container(
        width: 128,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: mood.accent.withAlpha(20),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: mood.accent.withAlpha(110), width: 1.5),
        ),
        child: Column(
          children: [
            Expanded(
              child: MoodFace(mood: mood, animation: _animation),
            ),
            const SizedBox(height: 8),
            Text(
              _dateLabel(widget.entry.loggedAt),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              mood.label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: mood.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTimeline extends StatelessWidget {
  const _EmptyTimeline();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text(
        'Tap a face above to log your first mood.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _TimelineError extends StatelessWidget {
  const _TimelineError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Could not load entries: $error'));
  }
}

String _dateLabel(DateTime date, {DateTime? now}) {
  final today = _atMidnight(now ?? DateTime.now());
  final day = _atMidnight(date);
  final diff = today.difference(day).inDays;
  return switch (diff) {
    0 => 'Today',
    1 => 'Yesterday',
    _ => '${_monthShort[date.month - 1]} ${date.day}',
  };
}

DateTime _atMidnight(DateTime date) =>
    DateTime(date.year, date.month, date.day);

const _monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
