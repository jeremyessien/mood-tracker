import 'package:flutter/material.dart';

enum Mood {
  amazing(
    label: 'Amazing',
    accent: Color(0xFF22C55E),
    mouthCurvature: 0.85,
    eyebrowTilt: 0,
    eyeScale: 1.25,
    eyeOffsetY: 0,
  ),
  happy(
    label: 'Happy',
    accent: Color(0xFF84CC16),
    mouthCurvature: 0.45,
    eyebrowTilt: 0,
    eyeScale: 1,
    eyeOffsetY: 0,
  ),
  neutral(
    label: 'Okay',
    accent: Color(0xFFFACC15),
    mouthCurvature: 0,
    eyebrowTilt: 0,
    eyeScale: 1,
    eyeOffsetY: 0,
  ),
  sad(
    label: 'Sad',
    accent: Color(0xFFFB923C),
    mouthCurvature: -0.5,
    eyebrowTilt: 0.18,
    eyeScale: 0.95,
    eyeOffsetY: 0.04,
  ),
  awful(
    label: 'Awful',
    accent: Color(0xFFEF4444),
    mouthCurvature: -0.9,
    eyebrowTilt: 0.28,
    eyeScale: 0.9,
    eyeOffsetY: 0.07,
  );

  const Mood({
    required this.label,
    required this.accent,
    required this.mouthCurvature,
    required this.eyebrowTilt,
    required this.eyeScale,
    required this.eyeOffsetY,
  });

  final String label;
  final Color accent;
  final double mouthCurvature;
  final double eyebrowTilt;
  final double eyeScale;
  final double eyeOffsetY;
}
