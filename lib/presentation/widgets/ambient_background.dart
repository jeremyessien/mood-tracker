import 'dart:ui';

import 'package:flutter/material.dart';

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF7ED), Color(0xFFFEF3C7), Color(0xFFFFE4E6)],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
        const Positioned(
          top: -140,
          left: -100,
          child: _Blob(color: Color(0xFFFB923C), diameter: 360),
        ),
        const Positioned(
          bottom: -160,
          right: -120,
          child: _Blob(color: Color(0xFF22C55E), diameter: 320),
        ),
        const Positioned(
          top: 220,
          right: -60,
          child: _Blob(color: Color(0xFFFACC15), diameter: 220, alpha: 60),
        ),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.diameter, this.alpha = 90});

  final Color color;
  final double diameter;
  final int alpha;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withAlpha(alpha),
          ),
        ),
      ),
    );
  }
}
