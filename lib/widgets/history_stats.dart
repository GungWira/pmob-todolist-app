import 'package:flutter/material.dart';

import '../models/task.dart';

class HistoryStats extends StatelessWidget {
  final List<Task> tasks;

  const HistoryStats({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final streak = _streak(tasks);
    final fastest = _fastest(tasks);
    final longest = _longest(tasks);

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.local_fire_department,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Streak $streak hari',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        streak == 0
                            ? 'Selesaikan tugas untuk memulai'
                            : 'Terus selesaikan tugas setiap hari',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _Record(
                    icon: Icons.bolt,
                    label: 'Tercepat',
                    value: fastest,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Record(
                    icon: Icons.hourglass_bottom,
                    label: 'Terlama',
                    value: longest,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int _streak(List<Task> tasks) {
    final days = <DateTime>{
      for (final task in tasks)
        if (task.hatchedAt != null) _day(task.hatchedAt!),
    };
    var cursor = _day(DateTime.now());
    if (!days.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  Duration? _fastest(List<Task> tasks) {
    Duration? result;
    for (final task in tasks) {
      final duration = task.incubationDuration;
      if (result == null || duration < result) result = duration;
    }
    return result;
  }

  Duration? _longest(List<Task> tasks) {
    Duration? result;
    for (final task in tasks) {
      final duration = task.incubationDuration;
      if (result == null || duration > result) result = duration;
    }
    return result;
  }

  DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
}

class _Record extends StatelessWidget {
  final IconData icon;
  final String label;
  final Duration? value;

  const _Record({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: theme.hintColor),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value == null ? '—' : Task.formatDuration(value!),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
