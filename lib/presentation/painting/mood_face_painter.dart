import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/mood.dart';

class MoodFacePainter extends CustomPainter {
  MoodFacePainter({
    required this.mood,
    Animation<double>? animation,
    this.featureColor = const Color(0xFF1F2937),
  }) : _animation = animation,
       super(repaint: animation);

  final Mood mood;
  final Color featureColor;
  final Animation<double>? _animation;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = min(size.width, size.height) / 2;
    final center = size.center(Offset.zero);

    _paintFace(canvas, center, radius);
    _paintEyes(canvas, center, radius);
    _paintEyebrows(canvas, center, radius);
    _paintMouth(canvas, center, radius);
  }

  void _paintFace(Canvas canvas, Offset center, double radius) {
    final fill = Paint()
      ..color = mood.accent.withAlpha(51)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = mood.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.05;
    canvas.drawCircle(center, radius * 0.92, fill);
    canvas.drawCircle(center, radius * 0.92, stroke);
  }

  void _paintEyes(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = featureColor
      ..style = PaintingStyle.fill;
    final eyeY = center.dy - radius * 0.18 + radius * mood.eyeOffsetY;
    final eyeX = radius * 0.30;
    final eyeRadius = radius * 0.08 * mood.eyeScale;
    canvas.drawCircle(Offset(center.dx - eyeX, eyeY), eyeRadius, paint);
    canvas.drawCircle(Offset(center.dx + eyeX, eyeY), eyeRadius, paint);
  }

  void _paintEyebrows(Canvas canvas, Offset center, double radius) {
    if (mood.eyebrowTilt == 0.0) return;
    final paint = Paint()
      ..color = featureColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.06
      ..strokeCap = StrokeCap.round;
    final browY = center.dy - radius * 0.42;
    final browX = radius * 0.30;
    final browLength = radius * 0.28;
    _drawBrow(
      canvas,
      paint,
      Offset(center.dx - browX, browY),
      browLength,
      isLeft: true,
    );
    _drawBrow(
      canvas,
      paint,
      Offset(center.dx + browX, browY),
      browLength,
      isLeft: false,
    );
  }

  void _drawBrow(
    Canvas canvas,
    Paint paint,
    Offset anchor,
    double length, {
    required bool isLeft,
  }) {
    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.rotate(isLeft ? -mood.eyebrowTilt : mood.eyebrowTilt);
    canvas.drawLine(Offset(-length / 2, 0), Offset(length / 2, 0), paint);
    canvas.restore();
  }

  void _paintMouth(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = featureColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.07
      ..strokeCap = StrokeCap.round;
    final mouthY = center.dy + radius * 0.32;
    final mouthWidth = radius * 0.55;
    final controlY = mouthY + radius * 0.4 * _animatedCurvature;
    final path = Path()
      ..moveTo(center.dx - mouthWidth / 2, mouthY)
      ..quadraticBezierTo(
        center.dx,
        controlY,
        center.dx + mouthWidth / 2,
        mouthY,
      );
    canvas.drawPath(path, paint);
  }

  double get _animatedCurvature {
    final animation = _animation;
    if (animation == null) return mood.mouthCurvature;
    final t = animation.value;
    final wobble = sin(t * pi * 3) * (1 - t) * 0.35;
    return mood.mouthCurvature * (1 + wobble);
  }

  @override
  bool shouldRepaint(MoodFacePainter old) =>
      old.mood != mood ||
      old._animation != _animation ||
      old.featureColor != featureColor;
}
