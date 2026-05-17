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
            for (final (index, mood) in Mood.values.indexed)
              SizedBox(
                width: tileWidth,
                child: _StaggeredMount(
                  delay: Duration(milliseconds: 80 * index),
                  child: _MoodPickerTile(
                    mood: mood,
                    onLog: () => _log(context, ref, mood),
                  ),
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

class _StaggeredMount extends StatefulWidget {
  const _StaggeredMount({required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_StaggeredMount> createState() => _StaggeredMountState();
}

class _StaggeredMountState extends State<_StaggeredMount> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (!mounted) return;
      setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    const motionDuration = Duration(milliseconds: 420);
    return AnimatedSlide(
      offset: _shown ? Offset.zero : const Offset(0, 0.25),
      duration: motionDuration,
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: motionDuration,
        curve: Curves.easeOut,
        child: widget.child,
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
  bool _hovered = false;
  bool _pressed = false;

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  void _handleTap() {
    _animation.forward(from: 0);
    widget.onLog();
  }

  double get _scale => switch ((_pressed, _hovered)) {
    (true, _) => 0.95,
    (_, true) => 1.06,
    _ => 1.0,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.mood.accent;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: _handleTap,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: _hovered ? accent.withAlpha(18) : Colors.transparent,
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: accent.withAlpha(60),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ]
                  : const [],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MoodFace(mood: widget.mood, animation: _animation),
                const SizedBox(height: 10),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: (theme.textTheme.labelMedium ?? const TextStyle())
                      .copyWith(
                        color: _hovered
                            ? accent
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: _hovered
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                  child: Text(widget.mood.label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
