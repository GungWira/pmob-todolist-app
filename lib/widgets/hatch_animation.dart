import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/ergon_theme.dart';
import 'egg_widget.dart';

class HatchAnimationDialog extends StatefulWidget {
  final String title;
  final Duration duration;
  final bool isLate;
  final VoidCallback onDismiss;

  const HatchAnimationDialog({
    super.key,
    required this.title,
    required this.duration,
    this.isLate = false,
    required this.onDismiss,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required Duration duration,
    bool isLate = false,
    required VoidCallback onDismiss,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'HatchAnimation',
      pageBuilder: (context, _, _) {
        return HatchAnimationDialog(
          title: title,
          duration: duration,
          isLate: isLate,
          onDismiss: onDismiss,
        );
      },
    );
  }

  @override
  State<HatchAnimationDialog> createState() => _HatchAnimationDialogState();
}

class _HatchAnimationDialogState extends State<HatchAnimationDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shakeAnimation;
  late final Animation<double> _scaleAnimation;
  late final List<_ConfettiPiece> _confetti;
  bool _hatched = false;

  @override
  void initState() {
    super.initState();
    _confetti = _generateConfetti(widget.isLate ? 16 : 32);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    _shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.16), weight: 1),
          TweenSequenceItem(tween: Tween(begin: -0.16, end: 0.16), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 0.16, end: -0.18), weight: 2),
          TweenSequenceItem(tween: Tween(begin: -0.18, end: 0.18), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 0.18, end: 0.0), weight: 1),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.52, curve: Curves.easeInOut),
          ),
        );

    _scaleAnimation = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.54, 0.85, curve: Curves.elasticOut),
      ),
    );

    _controller.addListener(() {
      if (_controller.value >= 0.54 && !_hatched) {
        setState(() => _hatched = true);
      }
    });

    _controller.forward();
  }

  List<_ConfettiPiece> _generateConfetti(int count) {
    final rng = math.Random(42);
    final palette = widget.isLate
        ? const [
            ErgonPalette.marigold500,
            ErgonPalette.yellow400,
            Color(0xFFDFA653),
            Color(0xFFEFE8DC),
          ]
        : const [
            ErgonPalette.orange600,
            ErgonPalette.tangerine500,
            ErgonPalette.marigold500,
            ErgonPalette.yellow400,
            ErgonPalette.canary300,
            Color(0xFFFFF7E6),
          ];

    return List.generate(count, (i) {
      final angle = (i / count) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.35;
      final speed = 110 + rng.nextDouble() * 170;
      return _ConfettiPiece(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 65,
        size: 7 + rng.nextDouble() * 8,
        spin: (rng.nextDouble() - 0.5) * 8,
        rotation: rng.nextDouble() * math.pi * 2,
        shape: i % 4,
        color: palette[i % palette.length],
      );
    });
  }

  void _skipAnimation() {
    if (_controller.isAnimating || !_hatched) {
      _controller.value = 1.0;
      if (!_hatched) {
        setState(() => _hatched = true);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    if (d.inDays > 0) {
      final hours = d.inHours % 24;
      return hours > 0 ? '${d.inDays} h $hours j' : '${d.inDays} hari';
    }
    if (d.inHours > 0) {
      final minutes = d.inMinutes % 60;
      return minutes > 0 ? '${d.inHours} j $minutes mnt' : '${d.inHours} jam';
    }
    final mins = math.max(1, d.inMinutes);
    return '$mins mnt';
  }

  @override
  Widget build(BuildContext context) {
    final durationText = _formatDuration(widget.duration);

    return Scaffold(
      backgroundColor: const Color(0xEB181411),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _skipAnimation,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final confettiProgress = ((_controller.value - 0.54) / 0.46)
                    .clamp(0.0, 1.0);
                if (confettiProgress <= 0) return const SizedBox.shrink();
                return CustomPaint(
                  painter: _ConfettiPainter(
                    pieces: _confetti,
                    progress: confettiProgress,
                  ),
                );
              },
            ),
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          if (!_hatched) {
                            return Transform.rotate(
                              angle: _shakeAnimation.value,
                              child: EggWidget(
                                crackStage: 3,
                                isRotten: widget.isLate,
                                size: 136,
                              ),
                            );
                          }
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: EggWidget(
                              isHatched: true,
                              isLateHatch: widget.isLate,
                              size: 144,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      if (!_hatched)
                        const Text(
                          'Ketuk layar untuk lewati',
                          style: TextStyle(
                            color: Color(0xFF9C9389),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else ...[
                        Text(
                          widget.isLate
                              ? '${widget.title} selesai terlambat!'
                              : '${widget.title} selesai!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Lama dikerjakan: $durationText',
                          style: ErgonTheme.tabular(
                            const TextStyle(
                              color: Color(0xFFB8B0A6),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (widget.isLate) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x38F06455),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: const Color(0x66F06455),
                              ),
                            ),
                            child: const Text(
                              'Selesai terlambat',
                              style: TextStyle(
                                color: Color(0xFFFFB4AB),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            widget.onDismiss();
                          },
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('Kembali ke Tugas'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  final double vx;
  final double vy;
  final double size;
  final double spin;
  final double rotation;
  final int shape;
  final Color color;

  const _ConfettiPiece({
    required this.vx,
    required this.vy,
    required this.size,
    required this.spin,
    required this.rotation,
    required this.shape,
    required this.color,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> pieces;
  final double progress;

  const _ConfettiPainter({required this.pieces, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.42);
    final t = Curves.easeOutCubic.transform(progress);
    final alpha = progress > 0.72
        ? (1.0 - (progress - 0.72) / 0.28).clamp(0.0, 1.0)
        : 1.0;

    for (final p in pieces) {
      final dx = origin.dx + p.vx * t;
      final dy = origin.dy + p.vy * t + 145 * progress * progress;
      final angle = p.rotation + p.spin * progress;
      final paint = Paint()..color = p.color.withValues(alpha: alpha);

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(angle);

      switch (p.shape) {
        case 0:
          canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
        case 1:
          final tri = Path()
            ..moveTo(0, -p.size * 0.6)
            ..lineTo(p.size * 0.55, p.size * 0.5)
            ..lineTo(-p.size * 0.55, p.size * 0.5)
            ..close();
          canvas.drawPath(tri, paint);
        case 2:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.size * 1.1,
                height: p.size * 0.45,
              ),
              const Radius.circular(2),
            ),
            paint,
          );
        default:
          final wedge = Path()
            ..moveTo(-p.size * 0.5, p.size * 0.5)
            ..lineTo(p.size * 0.5, p.size * 0.5)
            ..lineTo(p.size * 0.5, -p.size * 0.5)
            ..arcToPoint(
              Offset(-p.size * 0.5, p.size * 0.5),
              radius: Radius.circular(p.size),
              clockwise: false,
            )
            ..close();
          canvas.drawPath(wedge, paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) =>
      old.progress != progress;
}
