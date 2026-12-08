import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/ergon_theme.dart';

class ErgonBrandMark extends StatelessWidget {
  final double size;

  const ErgonBrandMark({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _BrandMarkPainter());
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 80;
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(20 * s),
    );
    canvas.save();
    canvas.clipRRect(rect);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = ErgonPalette.orange600,
    );

    final wedge = Path()
      ..moveTo(80 * s, 0)
      ..lineTo(48 * s, 0)
      ..lineTo(48 * s, 32 * s)
      ..arcToPoint(
        Offset(80 * s, 0),
        radius: Radius.circular(32 * s),
        clockwise: false,
      )
      ..close();
    canvas.drawPath(wedge, Paint()..color = ErgonPalette.marigold500);

    final egg = Path()
      ..moveTo(40 * s, 16 * s)
      ..cubicTo(29.5 * s, 16 * s, 22 * s, 31.5 * s, 22 * s, 45 * s)
      ..cubicTo(22 * s, 56.5 * s, 30 * s, 65 * s, 40 * s, 65 * s)
      ..cubicTo(50 * s, 65 * s, 58 * s, 56.5 * s, 58 * s, 45 * s)
      ..cubicTo(58 * s, 31.5 * s, 50.5 * s, 16 * s, 40 * s, 16 * s)
      ..close();
    canvas.drawPath(egg, Paint()..color = const Color(0xFFFFF7E6));

    final check = Path()
      ..moveTo(31.5 * s, 44.5 * s)
      ..lineTo(37.5 * s, 50.5 * s)
      ..lineTo(49.5 * s, 37 * s);
    canvas.drawPath(
      check,
      Paint()
        ..color = ErgonPalette.orange600
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(
      Offset(62 * s, 18 * s),
      5 * s,
      Paint()..color = ErgonPalette.canary300,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GoogleGIcon extends StatelessWidget {
  final double size;

  const GoogleGIcon({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _GoogleGPainter());
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - stroke) / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(
      rect,
      -0.75,
      -1.65,
      false,
      paint..color = const Color(0xFFEA4335),
    );
    canvas.drawArc(
      rect,
      -2.4,
      -1.5,
      false,
      paint..color = const Color(0xFFFBBC05),
    );
    canvas.drawArc(
      rect,
      2.38,
      -1.6,
      false,
      paint..color = const Color(0xFF34A853),
    );
    canvas.drawArc(
      rect,
      0.78,
      -0.82,
      false,
      paint..color = const Color(0xFF4285F4),
    );

    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.5),
      Offset(size.width * 0.96, size.height * 0.5),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ErgonAuthHeaderShapes extends StatelessWidget {
  const ErgonAuthHeaderShapes({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 112,
      width: double.infinity,
      child: CustomPaint(painter: _AuthShapesPainter(dark: dark)),
    );
  }
}

class _AuthShapesPainter extends CustomPainter {
  final bool dark;

  const _AuthShapesPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final wedge = Path()
      ..moveTo(0, 0)
      ..lineTo(78, 0)
      ..lineTo(78, 78)
      ..arcToPoint(
        const Offset(0, 0),
        radius: const Radius.circular(78),
        clockwise: true,
      )
      ..close();
    canvas.drawPath(
      wedge,
      Paint()
        ..color = dark
            ? ErgonPalette.yellow400.withValues(alpha: 0.14)
            : ErgonPalette.butter100,
    );

    canvas.drawCircle(
      const Offset(90, 26),
      13,
      Paint()
        ..color = ErgonPalette.yellow400.withValues(alpha: dark ? 0.25 : 0.45),
    );

    final rightStart = size.width - 72;
    canvas.drawRect(
      Rect.fromLTWH(rightStart, 0, 72, 72),
      Paint()
        ..color = dark
            ? ErgonPalette.orange600.withValues(alpha: 0.14)
            : const Color(0xFFFEF0E6),
    );

    final triPaint = Paint()
      ..color = ErgonPalette.tangerine500.withValues(alpha: dark ? 0.3 : 0.24);
    for (final offset in [
      Offset(rightStart, 0),
      Offset(rightStart + 36, 0),
      Offset(rightStart + 36, 36),
    ]) {
      final tri = Path()
        ..moveTo(offset.dx, offset.dy)
        ..lineTo(offset.dx + 36, offset.dy + 36)
        ..lineTo(offset.dx, offset.dy + 36)
        ..close();
      canvas.drawPath(tri, triPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuthShapesPainter old) => old.dark != dark;
}

class ErgonCornerTrim extends StatelessWidget {
  final double width;
  final double height;

  const ErgonCornerTrim({super.key, this.width = 76, this.height = 56});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: CustomPaint(
        size: Size(width, height),
        painter: _CornerTrimPainter(dark: dark),
      ),
    );
  }
}

class _CornerTrimPainter extends CustomPainter {
  final bool dark;

  const _CornerTrimPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final wedge = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width - 44, 0)
      ..lineTo(size.width - 44, 44)
      ..arcToPoint(
        Offset(size.width, 0),
        radius: const Radius.circular(44),
        clockwise: false,
      )
      ..close();
    canvas.drawPath(
      wedge,
      Paint()
        ..color = dark
            ? ErgonPalette.yellow400.withValues(alpha: 0.14)
            : ErgonPalette.butter100,
    );

    canvas.drawCircle(
      Offset(size.width - 44, 16),
      6.5,
      Paint()
        ..color = ErgonPalette.yellow400.withValues(alpha: dark ? 0.55 : 0.9),
    );

    final tri = Path()
      ..moveTo(size.width - 22, 36)
      ..lineTo(size.width - 6, 52)
      ..lineTo(size.width - 22, 52)
      ..close();
    canvas.drawPath(
      tri,
      Paint()
        ..color = ErgonPalette.tangerine500.withValues(
          alpha: dark ? 0.35 : 0.28,
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _CornerTrimPainter old) => old.dark != dark;
}

class ErgonMiniChick extends StatelessWidget {
  final bool isLate;
  final double size;

  const ErgonMiniChick({super.key, this.isLate = false, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MiniChickPainter(isLate: isLate),
    );
  }
}

class _MiniChickPainter extends CustomPainter {
  final bool isLate;

  const _MiniChickPainter({required this.isLate});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 36;
    canvas.drawCircle(
      Offset(18 * s, 18 * s),
      16 * s,
      Paint()
        ..color = isLate ? const Color(0xFFEFE8DC) : ErgonPalette.butter100,
    );
    canvas.drawCircle(
      Offset(18 * s, 16.5 * s),
      8.5 * s,
      Paint()
        ..color = isLate ? const Color(0xFFDFA653) : ErgonPalette.yellow400,
    );

    if (isLate) {
      final eyePaint = Paint()
        ..color = const Color(0xFF2B211A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * s
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(15 * s, 15.8 * s),
          width: 3.4 * s,
          height: 2.2 * s,
        ),
        0,
        math.pi,
        false,
        eyePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(21 * s, 15.8 * s),
          width: 3.4 * s,
          height: 2.2 * s,
        ),
        0,
        math.pi,
        false,
        eyePaint,
      );
    } else {
      final eyePaint = Paint()..color = const Color(0xFF1C1917);
      canvas.drawCircle(Offset(14.8 * s, 15.5 * s), 1.4 * s, eyePaint);
      canvas.drawCircle(Offset(21.2 * s, 15.5 * s), 1.4 * s, eyePaint);
    }

    final beak = Path()
      ..moveTo(16.2 * s, 18.2 * s)
      ..lineTo(19.8 * s, 18.2 * s)
      ..lineTo(18 * s, 20.8 * s)
      ..close();
    canvas.drawPath(
      beak,
      Paint()
        ..color = isLate ? const Color(0xFFC95E2B) : ErgonPalette.orange600,
    );

    final shell = Path()
      ..moveTo(9.5 * s, 22 * s)
      ..lineTo(13.2 * s, 24.4 * s)
      ..lineTo(18 * s, 21.8 * s)
      ..lineTo(22.8 * s, 24.4 * s)
      ..lineTo(26.5 * s, 22 * s)
      ..cubicTo(26 * s, 27.5 * s, 22.5 * s, 30.5 * s, 18 * s, 30.5 * s)
      ..cubicTo(13.5 * s, 30.5 * s, 10 * s, 27.5 * s, 9.5 * s, 22 * s)
      ..close();
    canvas.drawPath(
      shell,
      Paint()..color = isLate ? const Color(0xFFF7F2EA) : Colors.white,
    );
    canvas.drawPath(
      shell,
      Paint()
        ..color = isLate ? const Color(0xFFC4B6A1) : const Color(0xFFD7B78A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * s
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniChickPainter old) => old.isLate != isLate;
}

class ErgonEmptyTasksArt extends StatelessWidget {
  final double size;

  const ErgonEmptyTasksArt({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _EmptyTasksPainter());
  }
}

class _EmptyTasksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final outerBowl = Path()
      ..moveTo(16 * s, 58 * s)
      ..cubicTo(16 * s, 72 * s, 31 * s, 82 * s, 50 * s, 82 * s)
      ..cubicTo(69 * s, 82 * s, 84 * s, 72 * s, 84 * s, 58 * s)
      ..close();
    canvas.drawPath(
      outerBowl,
      Paint()..color = ErgonPalette.tangerine500.withValues(alpha: 0.22),
    );

    final innerBowl = Path()
      ..moveTo(22 * s, 58 * s)
      ..cubicTo(22 * s, 69 * s, 34.5 * s, 77 * s, 50 * s, 77 * s)
      ..cubicTo(65.5 * s, 77 * s, 78 * s, 69 * s, 78 * s, 58 * s)
      ..close();
    canvas.drawPath(
      innerBowl,
      Paint()..color = ErgonPalette.marigold500.withValues(alpha: 0.34),
    );

    final egg = Path()
      ..moveTo(50 * s, 22 * s)
      ..cubicTo(40.5 * s, 22 * s, 34 * s, 36 * s, 34 * s, 46.5 * s)
      ..cubicTo(34 * s, 53.5 * s, 40.5 * s, 58 * s, 50 * s, 58 * s)
      ..cubicTo(59.5 * s, 58 * s, 66 * s, 53.5 * s, 66 * s, 46.5 * s)
      ..cubicTo(66 * s, 36 * s, 59.5 * s, 22 * s, 50 * s, 22 * s)
      ..close();
    canvas.drawPath(
      egg,
      Paint()
        ..color = ErgonPalette.orange600.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * s,
    );

    final plusPaint = Paint()
      ..color = ErgonPalette.orange600
      ..strokeWidth = 2.8 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(50 * s, 35 * s), Offset(50 * s, 47 * s), plusPaint);
    canvas.drawLine(Offset(44 * s, 41 * s), Offset(56 * s, 41 * s), plusPaint);

    canvas.drawCircle(
      Offset(78 * s, 28 * s),
      5 * s,
      Paint()..color = ErgonPalette.yellow400,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
