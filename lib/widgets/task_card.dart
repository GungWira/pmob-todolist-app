import 'package:flutter/material.dart';
import '../models/task.dart';
import 'egg_widget.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remaining = task.remainingLabel;
    final rotten = task.isRotten;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              EggWidget(
                crackStage: task.crackStage,
                isRotten: rotten,
                size: 56,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Chip(
                          label: task.priorityLabel,
                          color: _priorityColor(theme),
                        ),
                        if (task.subtasks.isNotEmpty)
                          _Chip(
                            label:
                                '${task.subtasks.where((s) => s.done).length}/'
                                '${task.subtasks.length}',
                            color: theme.colorScheme.secondary,
                            icon: Icons.checklist,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          rotten ? Icons.warning_amber : Icons.schedule,
                          size: 14,
                          color: rotten
                              ? theme.colorScheme.error
                              : theme.hintColor,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            remaining ?? 'Tanpa deadline',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: rotten
                                  ? theme.colorScheme.error
                                  : theme.hintColor,
                              fontWeight: rotten
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.hourglass_bottom,
                          size: 14,
                          color: theme.hintColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          task.incubationLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _priorityColor(ThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    return switch (task.priority) {
      0 => dark ? Colors.green.shade300 : Colors.green.shade700,
      2 => dark ? Colors.red.shade300 : Colors.red.shade700,
      _ => dark ? Colors.orange.shade300 : Colors.orange.shade800,
    };
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const _Chip({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
