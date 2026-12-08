import 'package:flutter/material.dart';
import '../theme/ergon_theme.dart';

class EmptyState extends StatelessWidget {
  final String emoji;
  final String message;
  final Widget? illustration;

  const EmptyState({
    super.key,
    this.emoji = '',
    required this.message,
    this.illustration,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            illustration ?? Text(emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.inkSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
