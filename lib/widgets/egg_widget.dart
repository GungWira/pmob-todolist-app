import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/ergon_theme.dart';

class EggWidget extends StatelessWidget {
  final int crackStage;
  final bool isRotten;
  final bool isHatched;
  final bool isLateHatch;
  final double size;

  const EggWidget({
    super.key,
    this.crackStage = 0,
    this.isRotten = false,
    this.isHatched = false,
    this.isLateHatch = false,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ErgonEggPainter(
          crackStage: crackStage,
          isRotten: isRotten,
          isHatched: isHatched,
          isLateHatch: isLateHatch,
          dark: dark,
        ),
      ),
    );
  }
}

class _ErgonEggPainter extends CustomPainter {
  final int crackStage;
  final bool isRotten;
  final bool isHatched;
  final bool isLateHatch;
  final bool dark;

  const _ErgonEggPainter({
    required this.crackStage,
    required this.isRotten,
    required this.isHatched,
    required this.isLateHatch,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    if (isHatched) {
      isLateHatch ? _paintLateChick(canvas, s) : _paintHatchedChick(canvas, s);
      return;
    }
    if (isRotten) {
      _paintRottenEgg(canvas, s);
      return;
    }
    _paintActiveEgg(canvas, s);
  }

  void _paintShadow(Canvas canvas, double s, {double rx = 20, double y = 89}) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(50 * s, y * s),
        width: rx * 2 * s,
        height: 7 * s,
      ),
      Paint()
        ..color = dark
            ? Colors.black.withValues(alpha: 0.35)
            : const Color(0xFFE5DACB),
    );
  }

  Path _eggPath(double s, {double topY = 13}) {
    return Path()
      ..moveTo(50 * s, topY * s)
      ..cubicTo(33.5 * s, topY * s, 22 * s, 38 * s, 22 * s, 57.5 * s)
      ..cubicTo(22 * s, 75.5 * s, 34 * s, 86.5 * s, 50 * s, 86.5 * s)
      ..cubicTo(66 * s, 86.5 * s, 78 * s, 75.5 * s, 78 * s, 57.5 * s)
      ..cubicTo(78 * s, 38 * s, 66.5 * s, topY * s, 50 * s, topY * s)
      ..close();
  }

  void _paintActiveEgg(Canvas canvas, double s) {
    if (crackStage >= 3) {
      canvas.drawCircle(
        Offset(50 * s, 52 * s),
        38 * s,
        Paint()
          ..color = dark
              ? ErgonPalette.yellow400.withValues(alpha: 0.16)
              : ErgonPalette.butter100,
      );
    }

    _paintShadow(canvas, s);

    final egg = _eggPath(s);
    canvas.save();
    canvas.clipPath(egg);
    canvas.drawPath(egg, Paint()..color = const Color(0xFFFFF4E0));
    canvas.drawRect(
      Rect.fromLTWH(50 * s, 0, 50 * s, 100 * s),
      Paint()..color = const Color(0xFFF5DFBA),
    );

    if (crackStage == 0) {
      canvas.drawCircle(
        Offset(37 * s, 40 * s),
        2.5 * s,
        Paint()..color = const Color(0xFFE9CBA0),
      );
      canvas.drawCircle(
        Offset(64 * s, 60 * s),
        2.2 * s,
        Paint()..color = const Color(0xFFDFBC8A),
      );
      canvas.drawCircle(
        Offset(39 * s, 68 * s),
        1.8 * s,
        Paint()..color = const Color(0xFFE9CBA0),
      );
    } else if (crackStage == 1) {
      _paintStage1Cracks(canvas, s);
    } else if (crackStage == 2) {
      _paintStage2Cracks(canvas, s);
    } else {
      _paintStage3Cracks(canvas, s);
    }
    canvas.restore();

    canvas.drawPath(
      egg,
      Paint()
        ..color = crackStage >= 3
            ? ErgonPalette.orange600
            : crackStage == 2
            ? const Color(0xFFD2AE7D)
            : const Color(0xFFD7B78A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * s,
    );

    if (crackStage == 1) {
      final shard = Path()
        ..moveTo(69 * s, 23 * s)
        ..lineTo(74 * s, 28 * s)
        ..lineTo(69 * s, 28 * s)
        ..close();
      canvas.drawPath(shard, Paint()..color = ErgonPalette.marigold500);
    } else if (crackStage >= 3) {
      _paintStar(
        canvas,
        Offset(84 * s, 24 * s),
        7 * s,
        ErgonPalette.tangerine500,
      );
      canvas.drawCircle(
        Offset(16 * s, 28 * s),
        3.4 * s,
        Paint()..color = ErgonPalette.yellow400,
      );
      canvas.drawCircle(
        Offset(82 * s, 72 * s),
        2.4 * s,
        Paint()..color = ErgonPalette.canary300,
      );
    }
  }

  void _paintStage1Cracks(Canvas canvas, double s) {
    final crack = Paint()
      ..color = const Color(0xFF4A3525)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final main = Path()
      ..moveTo(64 * s, 27 * s)
      ..lineTo(54 * s, 37 * s)
      ..lineTo(60 * s, 45 * s)
      ..lineTo(52 * s, 52 * s);
    canvas.drawPath(main, crack);

    final branch = Path()
      ..moveTo(54 * s, 37 * s)
      ..lineTo(46 * s, 39 * s);
    canvas.drawPath(branch, crack..strokeWidth = 2.0 * s);
  }

  void _paintStage2Cracks(Canvas canvas, double s) {
    final peek = Path()
      ..moveTo(43 * s, 52 * s)
      ..lineTo(51 * s, 44 * s)
      ..lineTo(59 * s, 52 * s)
      ..lineTo(51 * s, 59 * s)
      ..close();
    canvas.drawPath(peek, Paint()..color = ErgonPalette.yellow400);

    final crack = Paint()
      ..color = const Color(0xFF4A3525)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final main = Path()
      ..moveTo(25 * s, 50 * s)
      ..lineTo(36 * s, 45 * s)
      ..lineTo(44 * s, 53 * s)
      ..lineTo(56 * s, 43 * s)
      ..lineTo(65 * s, 52 * s)
      ..lineTo(75 * s, 46 * s);
    canvas.drawPath(main, crack);

    final b1 = Path()
      ..moveTo(44 * s, 53 * s)
      ..lineTo(40 * s, 64 * s);
    final b2 = Path()
      ..moveTo(56 * s, 43 * s)
      ..lineTo(61 * s, 33 * s);
    canvas.drawPath(b1, crack..strokeWidth = 2.0 * s);
    canvas.drawPath(b2, crack);
  }

  void _paintStage3Cracks(Canvas canvas, double s) {
    final fissure = Path()
      ..moveTo(21 * s, 51 * s)
      ..lineTo(34 * s, 43 * s)
      ..lineTo(44 * s, 54 * s)
      ..lineTo(55 * s, 42 * s)
      ..lineTo(66 * s, 54 * s)
      ..lineTo(79 * s, 47 * s);

    canvas.drawPath(
      fissure,
      Paint()
        ..color = ErgonPalette.yellow400
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.0 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      fissure,
      Paint()
        ..color = ErgonPalette.orange600
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintRottenEgg(Canvas canvas, double s) {
    _paintShadow(canvas, s);

    final wisp = Paint()
      ..color = const Color(0xFF8F9B82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4 * s
      ..strokeCap = StrokeCap.round;

    for (final pt in [Offset(38, 14), Offset(50, 11), Offset(62, 15)]) {
      final path = Path()
        ..moveTo(pt.dx * s, pt.dy * s)
        ..cubicTo(
          (pt.dx - 2) * s,
          (pt.dy - 4) * s,
          (pt.dx + 2) * s,
          (pt.dy - 7) * s,
          pt.dx * s,
          (pt.dy - 10) * s,
        );
      canvas.drawPath(path, wisp);
    }

    final egg = _eggPath(s, topY: 19);
    canvas.save();
    canvas.clipPath(egg);
    canvas.drawPath(egg, Paint()..color = const Color(0xFFA8B59B));
    canvas.drawRect(
      Rect.fromLTWH(50 * s, 0, 50 * s, 100 * s),
      Paint()..color = const Color(0xFF8E9C81),
    );
    canvas.drawCircle(
      Offset(38 * s, 48 * s),
      5 * s,
      Paint()..color = const Color(0xFF7C8A6F),
    );
    canvas.drawCircle(
      Offset(62 * s, 61 * s),
      6 * s,
      Paint()..color = const Color(0xFF738166),
    );
    final miniCrack = Path()
      ..moveTo(40 * s, 67 * s)
      ..lineTo(47 * s, 62 * s)
      ..lineTo(53 * s, 67 * s);
    canvas.drawPath(
      miniCrack,
      Paint()
        ..color = const Color(0xFF4D5744)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    canvas.drawPath(
      egg,
      Paint()
        ..color = const Color(0xFF6B785F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s,
    );
  }

  void _paintHatchedChick(Canvas canvas, double s) {
    _paintShadow(canvas, s, rx: 22, y: 90);

    final tuft = Path()
      ..moveTo(48 * s, 19 * s)
      ..cubicTo(46 * s, 12 * s, 52 * s, 11 * s, 53 * s, 18 * s)
      ..cubicTo(56 * s, 13 * s, 60 * s, 16 * s, 55 * s, 21 * s);
    canvas.drawPath(
      tuft,
      Paint()
        ..color = ErgonPalette.tangerine500
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final leftWing = Path()
      ..moveTo(16 * s, 52 * s)
      ..cubicTo(16 * s, 47 * s, 21 * s, 44 * s, 26 * s, 46 * s)
      ..lineTo(28 * s, 55 * s)
      ..cubicTo(22 * s, 57 * s, 16 * s, 56 * s, 16 * s, 52 * s)
      ..close();
    final rightWing = Path()
      ..moveTo(84 * s, 52 * s)
      ..cubicTo(84 * s, 47 * s, 79 * s, 44 * s, 74 * s, 46 * s)
      ..lineTo(72 * s, 55 * s)
      ..cubicTo(78 * s, 57 * s, 84 * s, 56 * s, 84 * s, 52 * s)
      ..close();
    canvas.drawPath(leftWing, Paint()..color = ErgonPalette.marigold500);
    canvas.drawPath(rightWing, Paint()..color = ErgonPalette.marigold500);

    canvas.drawCircle(
      Offset(50 * s, 45 * s),
      23 * s,
      Paint()..color = ErgonPalette.yellow400,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(50 * s, 45 * s), radius: 23 * s),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = const Color(0xFFF7B11B),
    );

    final eye = Paint()..color = const Color(0xFF1C1917);
    canvas.drawCircle(Offset(41 * s, 43 * s), 3 * s, eye);
    canvas.drawCircle(Offset(59 * s, 43 * s), 3 * s, eye);

    final blush = Paint()
      ..color = ErgonPalette.tangerine500.withValues(alpha: 0.45);
    canvas.drawCircle(Offset(34.5 * s, 48.5 * s), 3.4 * s, blush);
    canvas.drawCircle(Offset(65.5 * s, 48.5 * s), 3.4 * s, blush);

    final beak = Path()
      ..moveTo(45.5 * s, 47 * s)
      ..lineTo(54.5 * s, 47 * s)
      ..lineTo(50 * s, 54 * s)
      ..close();
    canvas.drawPath(beak, Paint()..color = ErgonPalette.orange600);

    _paintShellCup(
      canvas,
      s,
      leftColor: const Color(0xFFFFF4E0),
      rightColor: const Color(0xFFF5DFBA),
      strokeColor: const Color(0xFFD7B78A),
    );
  }

  void _paintLateChick(Canvas canvas, double s) {
    _paintShadow(canvas, s, rx: 22, y: 90);

    final tuft = Path()
      ..moveTo(47 * s, 21 * s)
      ..cubicTo(43 * s, 17 * s, 40 * s, 20 * s, 42 * s, 24 * s);
    canvas.drawPath(
      tuft,
      Paint()
        ..color = const Color(0xFFB88339)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * s
        ..strokeCap = StrokeCap.round,
    );

    final drop = Path()
      ..moveTo(76 * s, 28 * s)
      ..lineTo(80 * s, 35 * s)
      ..arcToPoint(
        Offset(72 * s, 35 * s),
        radius: Radius.circular(4 * s),
        clockwise: true,
      )
      ..close();
    canvas.drawPath(drop, Paint()..color = const Color(0xFF6BAED6));

    canvas.drawCircle(
      Offset(50 * s, 46 * s),
      22.5 * s,
      Paint()..color = const Color(0xFFDFA653),
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(50 * s, 46 * s), radius: 22.5 * s),
      -math.pi / 2,
      math.pi,
      true,
      Paint()..color = const Color(0xFFD19643),
    );

    final sleepy = Paint()
      ..color = const Color(0xFF2B211A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * s
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(41 * s, 44 * s),
        width: 8 * s,
        height: 5 * s,
      ),
      0,
      math.pi,
      false,
      sleepy,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(59 * s, 44 * s),
        width: 8 * s,
        height: 5 * s,
      ),
      0,
      math.pi,
      false,
      sleepy,
    );

    final beak = Path()
      ..moveTo(46.5 * s, 50 * s)
      ..lineTo(53.5 * s, 50 * s)
      ..lineTo(50 * s, 55 * s)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFC95E2B));

    _paintShellCup(
      canvas,
      s,
      leftColor: const Color(0xFFEFE8DC),
      rightColor: const Color(0xFFE0D6C6),
      strokeColor: const Color(0xFFC4B6A1),
    );
  }

  void _paintShellCup(
    Canvas canvas,
    double s, {
    required Color leftColor,
    required Color rightColor,
    required Color strokeColor,
  }) {
    final cup = Path()
      ..moveTo(22 * s, 58 * s)
      ..lineTo(32 * s, 65 * s)
      ..lineTo(41 * s, 57 * s)
      ..lineTo(50 * s, 65 * s)
      ..lineTo(59 * s, 57 * s)
      ..lineTo(68 * s, 65 * s)
      ..lineTo(78 * s, 58 * s)
      ..cubicTo(78 * s, 76.5 * s, 66 * s, 87 * s, 50 * s, 87 * s)
      ..cubicTo(34 * s, 87 * s, 22 * s, 76.5 * s, 22 * s, 58 * s)
      ..close();

    canvas.save();
    canvas.clipPath(cup);
    canvas.drawPath(cup, Paint()..color = leftColor);
    canvas.drawRect(
      Rect.fromLTWH(50 * s, 50 * s, 50 * s, 50 * s),
      Paint()..color = rightColor,
    );
    canvas.restore();

    canvas.drawPath(
      cup,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * s
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintStar(Canvas canvas, Offset center, double r, Color color) {
    final star = Path()
      ..moveTo(center.dx, center.dy - r)
      ..lineTo(center.dx + r * 0.28, center.dy - r * 0.28)
      ..lineTo(center.dx + r, center.dy)
      ..lineTo(center.dx + r * 0.28, center.dy + r * 0.28)
      ..lineTo(center.dx, center.dy + r)
      ..lineTo(center.dx - r * 0.28, center.dy + r * 0.28)
      ..lineTo(center.dx - r, center.dy)
      ..lineTo(center.dx - r * 0.28, center.dy - r * 0.28)
      ..close();
    canvas.drawPath(star, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ErgonEggPainter old) =>
      old.crackStage != crackStage ||
      old.isRotten != isRotten ||
      old.isHatched != isHatched ||
      old.isLateHatch != isLateHatch ||
      old.dark != dark;
}
