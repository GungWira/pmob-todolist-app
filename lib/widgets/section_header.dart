import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  final String label;
  final bool warning;

  const SectionHeader({super.key, required this.label, this.warning = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = warning ? theme.colorScheme.error : theme.hintColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
      child: Row(
        children: [
          if (warning) ...[
            Icon(Icons.warning_amber, size: 16, color: color),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
