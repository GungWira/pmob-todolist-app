import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/ergon_theme.dart';
import 'ergon_brand_art.dart';

class TodaySummary extends StatelessWidget {
  static const _maxIcons = 8;

  final List<Task> completedToday;
  final int runningCount;
  final VoidCallback? onCreateTask;

  const TodaySummary({
    super.key,
    required this.completedToday,
    required this.runningCount,
    this.onCreateTask,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    final done = completedToday.length;
    final total = done + runningCount;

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
            child: total == 0
                ? _buildEmptyContent(colors)
                : _buildProgressContent(colors, done, total),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContent(ErgonColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildRing(
              colors,
              progress: 0,
              label: '0/0',
              textColor: colors.inkMuted,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Belum ada tugas hari ini',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colors.ink,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ayo mulai dengan membuat tugas pertamamu',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (onCreateTask != null) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onCreateTask,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Mulai tugas pertama'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProgressContent(ErgonColors colors, int done, int total) {
    final lateCount = completedToday.where((task) => task.isLateHatch).length;
    final progress = done / total;
    final percent = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildRing(
              colors,
              progress: progress,
              label: '$done/$total',
              textColor: colors.ink,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selesai hari ini',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: colors.ink,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$done dari $total tugas tuntas',
                    style: TextStyle(fontSize: 13, color: colors.inkSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.brandSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$percent%',
                style: ErgonTheme.tabular(
                  TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colors.brand,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (done > 0) ...[
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.canvasSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: _buildIconRow(colors),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              runningCount == 0
                  ? 'Tidak ada tugas yang berjalan'
                  : '$runningCount tugas masih berjalan',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: colors.inkSecondary,
              ),
            ),
            if (lateCount > 0)
              Text(
                '$lateCount terlambat',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.danger,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildRing(
    ErgonColors colors, {
    required double progress,
    required String label,
    required Color textColor,
  }) {
    return SizedBox(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 6.5,
              strokeCap: StrokeCap.round,
              color: colors.brand,
              backgroundColor: colors.surfaceMuted,
            ),
          ),
          Text(
            label,
            style: ErgonTheme.tabular(
              TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconRow(ErgonColors colors) {
    final shown = completedToday.take(_maxIcons).toList();
    final hidden = completedToday.length - shown.length;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final task in shown)
          ErgonMiniChick(isLate: task.isLateHatch, size: 28),
        if (hidden > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              '+$hidden',
              style: ErgonTheme.tabular(
                TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: colors.inkSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
