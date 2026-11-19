import 'package:flutter/material.dart';
import 'dart:math' as math;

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
  bool _hatched = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.15), weight: 1),
          TweenSequenceItem(tween: Tween(begin: -0.15, end: 0.15), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 0.15, end: -0.15), weight: 2),
          TweenSequenceItem(tween: Tween(begin: -0.15, end: 0.15), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 0.15, end: 0.0), weight: 1),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
          ),
        );

    _scaleAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 1.0, curve: Curves.elasticOut),
      ),
    );

    _controller.addListener(() {
      if (_controller.value >= 0.65 && !_hatched) {
        setState(() => _hatched = true);
      }
    });

    _controller.forward();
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
    final theme = Theme.of(context);
    final durationText = _formatDuration(widget.duration);

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.85),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  if (!_hatched) {
                    return Transform.rotate(
                      angle: _shakeAnimation.value,
                      child: const Text('🥚', style: TextStyle(fontSize: 110)),
                    );
                  }
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Text(
                      widget.isLate ? '🐤' : '🐣',
                      style: const TextStyle(fontSize: 120),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              if (_hatched) ...[
                Text(
                  widget.isLate
                      ? '${widget.title} selesai terlambat!'
                      : '${widget.title} selesai!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Lama dikerjakan: $durationText',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                if (widget.isLate) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Selesai terlambat',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onDismiss();
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Kembali ke Tugas'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
