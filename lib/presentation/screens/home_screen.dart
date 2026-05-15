import 'package:flutter/material.dart';

import '../widgets/ambient_background.dart';
import '../widgets/greeting.dart';
import '../widgets/mood_picker.dart';
import '../widgets/mood_timeline.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AmbientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Greeting(),
                    const SizedBox(height: 40),
                    const MoodPicker(),
                    const SizedBox(height: 48),
                    Text(
                      'Recent moods',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SizedBox(height: 200, child: MoodTimeline()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
