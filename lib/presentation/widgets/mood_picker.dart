import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/mood.dart';
import '../controllers/mood_controller.dart';
import 'mood_face.dart';

class MoodPicker extends ConsumerWidget {
  const MoodPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = constraints.maxWidth / Mood.values.length;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final mood in Mood.values)
              SizedBox(
                width: tileWidth,
                child: _MoodPickerTile(
                  mood: mood,
                  onLog: () => _log(context, ref, mood),
                ),
              ),
          ],
        );
      },
    );
  }

  void _log(BuildContext context, WidgetRef ref, Mood mood) {
    ref.read(moodControllerProvider.notifier).log(mood);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Logged ${mood.label.toLowerCase()}'),
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

class _MoodPickerTile extends StatefulWidget {
  const _MoodPickerTile({required this.mood, required this.onLog});

  final Mood mood;
  final VoidCallback onLog;

  @override
  State<_MoodPickerTile> createState() => _MoodPickerTileState();
}

class _MoodPickerTileState extends State<_MoodPickerTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    duration: const Duration(milliseconds: 600),
    vsync: this,
  );

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _handleTap() {
    _animation.forward(from: 0);
    widget.onLog();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkResponse(
      onTap: _handleTap,
      radius: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoodFace(mood: widget.mood, animation: _animation),
            const SizedBox(height: 8),
            Text(
              widget.mood.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
