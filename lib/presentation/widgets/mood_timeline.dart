import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/mood.dart';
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
    final isToday = _isSameDay(widget.entry.loggedAt, DateTime.now());
    return GestureDetector(
      onTap: _replay,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 132,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(225),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: mood.accent.withAlpha(isToday ? 220 : 70),
              width: isToday ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: mood.accent.withAlpha(isToday ? 70 : 30),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: MoodFace(mood: mood, animation: _animation),
              ),
              const SizedBox(height: 10),
              Text(
                _dateLabel(widget.entry.loggedAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                mood.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: mood.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTimeline extends StatefulWidget {
  const _EmptyTimeline();

  @override
  State<_EmptyTimeline> createState() => _EmptyTimelineState();
}

class _EmptyTimelineState extends State<_EmptyTimeline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    duration: const Duration(seconds: 3),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _scale = Tween<double>(
    begin: 0.94,
    end: 1.06,
  ).animate(CurvedAnimation(parent: _breath, curve: Curves.easeInOut));

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: 0.45,
            child: ScaleTransition(
              scale: _scale,
              child: const SizedBox.square(
                dimension: 72,
                child: MoodFace(mood: Mood.neutral),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tap a face above to log your first mood.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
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
    _ =>
      '${_dayOfWeekShort[date.weekday - 1]} · '
          '${_monthShort[date.month - 1]} ${date.day}',
  };
}

DateTime _atMidnight(DateTime date) =>
    DateTime(date.year, date.month, date.day);

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

const _dayOfWeekShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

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
