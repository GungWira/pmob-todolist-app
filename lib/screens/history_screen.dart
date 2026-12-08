import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/ergon_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/ergon_brand_art.dart';
import '../widgets/ergon_history_art.dart';
import '../widgets/history_stats.dart';
import '../widgets/section_header.dart';
import 'detail_screen.dart';

enum _HistoryFilter { all, week, month }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(TaskProvider provider) {
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            provider.error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
    }

    final all = provider.tasks.where((task) => task.isHatched).toList()
      ..sort((a, b) => b.hatchedAt!.compareTo(a.hatchedAt!));
    if (all.isEmpty) {
      return const EmptyState(
        message: 'Belum ada tugas yang selesai',
        illustration: ErgonEmptyHistoryArt(size: 96),
      );
    }
    final tasks = all.where(_matchesFilter).toList();

    return Column(
      children: [
        HistoryStats(tasks: all),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: SegmentedButton<_HistoryFilter>(
            segments: const [
              ButtonSegment(value: _HistoryFilter.all, label: Text('Semua')),
              ButtonSegment(value: _HistoryFilter.week, label: Text('7 hari')),
              ButtonSegment(
                value: _HistoryFilter.month,
                label: Text('Bulan ini'),
              ),
            ],
            selected: {_filter},
            onSelectionChanged: (selected) {
              setState(() => _filter = selected.first);
            },
            showSelectedIcon: false,
          ),
        ),
        Expanded(
          child: tasks.isEmpty
              ? const EmptyState(
                  message: 'Tidak ada tugas selesai pada periode ini',
                  illustration: ErgonEmptyHistoryArt(size: 96),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final previous = index == 0 ? null : tasks[index - 1];
                    final showDate =
                        previous == null ||
                        !DateUtils.isSameDay(
                          previous.hatchedAt,
                          task.hatchedAt,
                        );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showDate)
                          SectionHeader(
                            label: DateFormat(
                              'EEEE, d MMMM yyyy',
                              'id_ID',
                            ).format(task.hatchedAt!),
                          ),
                        _buildTaskTile(task),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  bool _matchesFilter(Task task) {
    final hatchedAt = task.hatchedAt;
    if (hatchedAt == null) return false;
    final now = DateTime.now();
    return switch (_filter) {
      _HistoryFilter.all => true,
      _HistoryFilter.week => !hatchedAt.isBefore(
        DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(const Duration(days: 6)),
      ),
      _HistoryFilter.month =>
        hatchedAt.year == now.year && hatchedAt.month == now.month,
    };
  }

  Widget _buildTaskTile(Task task) {
    final colors = ErgonColors.of(context);
    final time = DateFormat('HH:mm').format(task.hatchedAt!);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DetailScreen(initialTask: task)),
          );
        },
        leading: ErgonMiniChick(isLate: task.isLateHatch, size: 42),
        title: Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.w700, color: colors.ink),
        ),
        subtitle: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Selesai $time • '),
              TextSpan(
                text: task.incubationLabel,
                style: ErgonTheme.tabular(const TextStyle()),
              ),
            ],
          ),
          style: TextStyle(fontSize: 12.5, color: colors.inkSecondary),
        ),
        trailing: task.isLateHatch
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.dangerSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.dangerBorder),
                ),
                child: Text(
                  'Terlambat',
                  style: TextStyle(
                    color: colors.danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : Icon(Icons.chevron_right, color: colors.inkMuted),
      ),
    );
  }
}
