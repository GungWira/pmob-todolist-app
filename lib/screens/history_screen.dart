import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/egg_widget.dart';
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
    final tasks = all.where(_matchesFilter).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
              ? _buildEmpty(all.isNotEmpty)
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
                        if (showDate) _buildDateHeader(task.hatchedAt!),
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

  Widget _buildDateHeader(DateTime date) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Text(
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date),
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTaskTile(Task task) {
    final time = DateFormat('HH:mm').format(task.hatchedAt!);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DetailScreen(initialTask: task)),
          );
        },
        leading: EggWidget(
          isHatched: true,
          isLateHatch: task.isLateHatch,
          size: 42,
        ),
        title: Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('Selesai $time • ${task.incubationLabel}'),
        trailing: task.isLateHatch
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Terlambat',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                    fontSize: 12,
                  ),
                ),
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }

  Widget _buildEmpty(bool hasHistory) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🪺', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 12),
            Text(
              hasHistory
                  ? 'Tidak ada tugas selesai pada periode ini'
                  : 'Belum ada tugas yang selesai',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
