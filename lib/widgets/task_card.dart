import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/ergon_theme.dart';
import 'egg_widget.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;

  const TaskCard({super.key, required this.task, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    final remaining = task.remainingLabel;
    final rotten = task.isRotten;
    final ready = !rotten && task.crackStage == 3;
    final doneSubtasks = task.subtasks.where((s) => s.done).length;

    final borderColor = rotten
        ? colors.dangerBorder
        : ready
        ? colors.brandBorder
        : colors.border;
    final bgColor = rotten
        ? Color.alphaBlend(
            colors.dangerSoft.withValues(alpha: 0.4),
            colors.surface,
          )
        : colors.surface;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              EggWidget(
                crackStage: task.crackStage,
                isRotten: rotten,
                size: 52,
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
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.ink,
                        letterSpacing: -0.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Chip(
                          label: task.priorityLabel,
                          fg: _priorityFg(colors),
                          bg: _priorityBg(colors),
                        ),
                        if (task.subtasks.isNotEmpty)
                          _Chip(
                            label: ready
                                ? '$doneSubtasks/${task.subtasks.length} Siap'
                                : '$doneSubtasks/${task.subtasks.length}',
                            fg: ready ? colors.brand : colors.inkSecondary,
                            bg: ready ? colors.brandSoft : colors.surfaceMuted,
                            border: ready ? null : colors.border,
                            icon: ready
                                ? Icons.check_rounded
                                : Icons.checklist_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          rotten
                              ? Icons.warning_amber_rounded
                              : Icons.schedule_rounded,
                          size: 14,
                          color: rotten ? colors.danger : colors.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            remaining ?? 'Tanpa deadline',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: rotten ? colors.danger : colors.inkMuted,
                              fontWeight: rotten
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 13,
                          color: colors.inkMuted,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          task.incubationLabel,
                          style: ErgonTheme.tabular(
                            TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: colors.inkMuted,
                            ),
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

  Color _priorityFg(ErgonColors colors) {
    return switch (task.priority) {
      0 => colors.success,
      2 => colors.danger,
      _ => colors.warning,
    };
  }

  Color _priorityBg(ErgonColors colors) {
    return switch (task.priority) {
      0 => colors.successSoft,
      2 => colors.dangerSoft,
      _ => colors.warningSoft,
    };
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color fg;
  final Color bg;
  final Color? border;
  final IconData? icon;

  const _Chip({
    required this.label,
    required this.fg,
    required this.bg,
    this.border,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: border != null ? Border.all(color: border!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
