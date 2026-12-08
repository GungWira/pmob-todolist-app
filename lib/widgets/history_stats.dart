import 'package:flutter/material.dart';

import '../models/task.dart';
import '../theme/ergon_theme.dart';
import 'ergon_brand_art.dart';
import 'ergon_history_art.dart';

class HistoryStats extends StatelessWidget {
  final List<Task> tasks;

  const HistoryStats({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    final streak = _streak(tasks);
    final fastest = _fastest(tasks);
    final longest = _longest(tasks);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(top: 0, right: 0, child: ErgonCornerTrim()),
          Padding(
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
                        color: colors.yolkSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.brandBorder),
                      ),
                      alignment: Alignment.center,
                      child: const ErgonFlameIcon(size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Streak $streak hari',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: colors.ink,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            streak == 0
                                ? 'Selesaikan tugas untuk memulai'
                                : 'Terus selesaikan tugas setiap hari',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.inkSecondary,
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
                        icon: const ErgonBoltIcon(size: 15),
                        label: 'Tercepat',
                        value: fastest,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Record(
                        icon: const ErgonHourglassIcon(size: 15),
                        label: 'Terlama',
                        value: longest,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
  final Widget icon;
  final String label;
  final Duration? value;

  const _Record({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              icon,
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: colors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value == null ? '—' : Task.formatDuration(value!),
            style: ErgonTheme.tabular(
              TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
