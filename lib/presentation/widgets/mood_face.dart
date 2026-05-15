import 'package:flutter/material.dart';

import '../../domain/mood.dart';
import '../painting/mood_face_painter.dart';

class MoodFace extends StatelessWidget {
  const MoodFace({super.key, required this.mood, this.animation});

  final Mood mood;
  final Animation<double>? animation;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: MoodFacePainter(mood: mood, animation: animation),
      ),
    );
  }
}
