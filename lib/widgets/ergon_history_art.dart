import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/ergon_theme.dart';

class ErgonFlameIcon extends StatelessWidget {
  final double size;

  const ErgonFlameIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _FlamePainter());
  }
}

class _FlamePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final outer = Path()
      ..moveTo(12 * s, 2 * s)
      ..cubicTo(9.5 * s, 6 * s, 6 * s, 8.5 * s, 6 * s, 13.5 * s)
      ..cubicTo(6 * s, 18.5 * s, 8.8 * s, 22 * s, 12 * s, 22 * s)
      ..cubicTo(15.2 * s, 22 * s, 18 * s, 18.5 * s, 18 * s, 13.5 * s)
      ..cubicTo(18 * s, 8.5 * s, 14.5 * s, 6 * s, 12 * s, 2 * s)
      ..close();
    canvas.drawPath(outer, Paint()..color = ErgonPalette.orange600);

    final inner = Path()
      ..moveTo(12 * s, 10 * s)
      ..cubicTo(10.6 * s, 12.2 * s, 9.2 * s, 13.4 * s, 9.2 * s, 15.6 * s)
      ..cubicTo(9.2 * s, 17.8 * s, 10.6 * s, 19 * s, 12 * s, 19 * s)
      ..cubicTo(13.4 * s, 19 * s, 14.8 * s, 17.8 * s, 14.8 * s, 15.6 * s)
      ..cubicTo(14.8 * s, 13.4 * s, 13.4 * s, 12.2 * s, 12 * s, 10 * s)
      ..close();
    canvas.drawPath(inner, Paint()..color = ErgonPalette.canary300);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ErgonBoltIcon extends StatelessWidget {
  final double size;

  const ErgonBoltIcon({super.key, this.size = 15});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _BoltPainter());
  }
}

class _BoltPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final bolt = Path()
      ..moveTo(13.5 * s, 2 * s)
      ..lineTo(5 * s, 14 * s)
      ..lineTo(11 * s, 14 * s)
      ..lineTo(9.8 * s, 22 * s)
      ..lineTo(19 * s, 9.5 * s)
      ..lineTo(12.8 * s, 9.5 * s)
      ..close();
    canvas.drawPath(
      bolt,
      Paint()
        ..color = ErgonPalette.tangerine500
        ..style = PaintingStyle.fill
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ErgonHourglassIcon extends StatelessWidget {
  final double size;

  const ErgonHourglassIcon({super.key, this.size = 15});

  @override
  Widget build(BuildContext context) {
    final color = ErgonColors.of(context).inkSecondary;
    return CustomPaint(
      size: Size.square(size),
      painter: _HourglassPainter(color: color),
    );
  }
}

class _HourglassPainter extends CustomPainter {
  final Color color;

  const _HourglassPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final paint = Paint()..color = color;
    final top = Path()
      ..moveTo(6 * s, 5 * s)
      ..lineTo(18 * s, 5 * s)
      ..lineTo(12 * s, 11.4 * s)
      ..close();
    final bottom = Path()
      ..moveTo(6 * s, 19 * s)
      ..lineTo(18 * s, 19 * s)
      ..lineTo(12 * s, 12.6 * s)
      ..close();
    canvas.drawPath(top, paint);
    canvas.drawPath(bottom, paint);
    final bar = Paint()
      ..color = color
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(6 * s, 3 * s), Offset(18 * s, 3 * s), bar);
    canvas.drawLine(Offset(6 * s, 21 * s), Offset(18 * s, 21 * s), bar);
  }

  @override
  bool shouldRepaint(covariant _HourglassPainter old) => old.color != color;
}

class ErgonEmptyHistoryArt extends StatelessWidget {
  final double size;

  const ErgonEmptyHistoryArt({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      size: Size.square(size),
      painter: _EmptyHistoryPainter(dark: dark),
    );
  }
}

class _EmptyHistoryPainter extends CustomPainter {
  final bool dark;

  const _EmptyHistoryPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final center = Offset(50 * s, 50 * s);

    canvas.drawCircle(
      center,
      38 * s,
      Paint()
        ..color = dark
            ? ErgonPalette.yellow400.withValues(alpha: 0.14)
            : ErgonPalette.butter100,
    );

    final ring = _dashedCircle(center, 38 * s, 7 * s, 5 * s);
    canvas.drawPath(
      ring,
      Paint()
        ..color = ErgonPalette.marigold500.withValues(alpha: dark ? 0.7 : 1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * s
        ..strokeCap = StrokeCap.round,
    );

    final needle = Paint()
      ..color = ErgonPalette.orange600
      ..strokeWidth = 5 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(71 * s, 29 * s), needle);
    canvas.drawCircle(center, 5 * s, Paint()..color = ErgonPalette.orange600);

    final star = Path()
      ..moveTo(74 * s, 60 * s)
      ..quadraticBezierTo(75.4 * s, 68.6 * s, 84 * s, 70 * s)
      ..quadraticBezierTo(75.4 * s, 71.4 * s, 74 * s, 80 * s)
      ..quadraticBezierTo(72.6 * s, 71.4 * s, 64 * s, 70 * s)
      ..quadraticBezierTo(72.6 * s, 68.6 * s, 74 * s, 60 * s)
      ..close();
    canvas.drawPath(star, Paint()..color = ErgonPalette.yellow400);

    canvas.drawCircle(
      Offset(27 * s, 27 * s),
      4 * s,
      Paint()
        ..color = ErgonPalette.tangerine500.withValues(
          alpha: dark ? 0.6 : 0.45,
        ),
    );
  }

  Path _dashedCircle(Offset center, double radius, double dash, double gap) {
    final out = Path();
    final circle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    for (final metric in circle.computeMetrics()) {
      var start = 0.0;
      while (start < metric.length) {
        out.addPath(
          metric.extractPath(start, math.min(start + dash, metric.length)),
          Offset.zero,
        );
        start += dash + gap;
      }
    }
    return out;
  }

  @override
  bool shouldRepaint(covariant _EmptyHistoryPainter old) => old.dark != dark;
}
