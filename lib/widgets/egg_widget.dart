import 'package:flutter/material.dart';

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
    if (isHatched) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Text(
            isLateHatch ? '🐤' : '🐣',
            style: TextStyle(fontSize: size * 0.75),
          ),
        ),
      );
    }

    final eggColor = isRotten
        ? const Color(0xFF8D9983)
        : const Color(0xFFFFE0B2);
    final shadowColor = isRotten ? Colors.black38 : const Color(0xFFD7CCC8);

    return SizedBox(
      width: size * 0.85,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: eggColor,
              borderRadius: BorderRadius.all(
                Radius.elliptical(size * 0.42, size * 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: shadowColor.withValues(alpha: 0.6),
                  blurRadius: 10,
                  offset: const Offset(0, 8),
                ),
              ],
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isRotten
                    ? [const Color(0xFFA5B49D), const Color(0xFF6B7A60)]
                    : [const Color(0xFFFFF3E0), const Color(0xFFFFCC80)],
              ),
            ),
          ),
          if (crackStage > 0 && !isRotten)
            CustomPaint(
              size: Size(size * 0.85, size),
              painter: _EggCrackPainter(stage: crackStage),
            ),
          if (isRotten)
            Positioned(
              top: size * 0.2,
              child: Text('💨', style: TextStyle(fontSize: size * 0.25)),
            ),
        ],
      ),
    );
  }
}

class _EggCrackPainter extends CustomPainter {
  final int stage;

  _EggCrackPainter({required this.stage});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF8D6E63)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path1 = Path();
    path1.moveTo(size.width * 0.45, size.height * 0.35);
    path1.lineTo(size.width * 0.55, size.height * 0.45);
    path1.lineTo(size.width * 0.40, size.height * 0.55);
    path1.lineTo(size.width * 0.60, size.height * 0.65);
    canvas.drawPath(path1, paint);

    if (stage >= 2) {
      final path2 = Path();
      path2.moveTo(size.width * 0.65, size.height * 0.30);
      path2.lineTo(size.width * 0.75, size.height * 0.42);
      path2.lineTo(size.width * 0.70, size.height * 0.52);
      canvas.drawPath(path2, paint);

      final path3 = Path();
      path3.moveTo(size.width * 0.30, size.height * 0.40);
      path3.lineTo(size.width * 0.22, size.height * 0.50);
      path3.lineTo(size.width * 0.32, size.height * 0.60);
      canvas.drawPath(path3, paint);
    }

    if (stage >= 3) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.8)
        ..strokeWidth = 4.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final path4 = Path();
      path4.moveTo(size.width * 0.2, size.height * 0.5);
      path4.lineTo(size.width * 0.8, size.height * 0.5);
      canvas.drawPath(path4, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EggCrackPainter oldDelegate) =>
      oldDelegate.stage != stage;
}
