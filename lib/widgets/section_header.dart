import 'package:flutter/material.dart';
import '../theme/ergon_theme.dart';

class SectionHeader extends StatelessWidget {
  final String label;
  final bool warning;

  const SectionHeader({super.key, required this.label, this.warning = false});

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    final color = warning ? colors.danger : colors.inkMuted;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
      child: Row(
        children: [
          if (warning) ...[
            Icon(Icons.warning_amber_rounded, size: 15, color: color),
            const SizedBox(width: 6),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
