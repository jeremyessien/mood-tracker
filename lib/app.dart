import 'package:flutter/material.dart';

import 'presentation/screens/home_screen.dart';
import 'theme.dart';

class MoodTrackerApp extends StatelessWidget {
  const MoodTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mood Tracker',
      debugShowCheckedModeBanner: false,
      theme: buildMoodTrackerTheme(),
      home: const HomeScreen(),
    );
  }
}
