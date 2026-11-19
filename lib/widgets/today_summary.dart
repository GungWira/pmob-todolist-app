import 'package:flutter/material.dart';
import '../models/task.dart';

class TodaySummary extends StatelessWidget {
  static const _maxIcons = 8;

  final List<Task> completedToday;
  final int runningCount;

  const TodaySummary({
    super.key,
    required this.completedToday,
    required this.runningCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = completedToday.length;
    final total = done + runningCount;
    final lateCount = completedToday.where((task) => task.isLateHatch).length;
    final progress = total == 0 ? 0.0 : done / total;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                      Text(
                        '$done/$total',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selesai hari ini',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        total == 0
                            ? 'Belum ada tugas hari ini'
                            : '$done dari $total tugas',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (done > 0) ...[const SizedBox(height: 14), _buildIconRow(theme)],
            const SizedBox(height: 10),
            Text(
              runningCount == 0
                  ? 'Tidak ada tugas yang berjalan'
                  : '$runningCount tugas masih berjalan',
              style: theme.textTheme.bodySmall,
            ),
            if (lateCount > 0)
              Text(
                '$lateCount di antaranya selesai terlambat',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconRow(ThemeData theme) {
    final shown = completedToday.take(_maxIcons).toList();
    final hidden = completedToday.length - shown.length;

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final task in shown)
          Text(
            task.isLateHatch ? '🐤' : '🐣',
            style: const TextStyle(fontSize: 26),
          ),
        if (hidden > 0)
          Text(
            '+$hidden',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.hintColor,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}
