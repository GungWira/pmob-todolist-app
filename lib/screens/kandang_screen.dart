import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/task_provider.dart';
import '../theme/ergon_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/ergon_brand_art.dart';
import '../widgets/offline_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/task_card.dart';
import '../widgets/today_summary.dart';
import 'detail_screen.dart';
import 'task_form_screen.dart';

const _kandangEmpty = EmptyState(
  illustration: ErgonEmptyTasksArt(size: 92),
  message: 'Daftar tugas yang berjalan akan tampil di sini',
);

const _kandangAllDone = EmptyState(
  illustration: ErgonEmptyTasksArt(size: 92),
  message: 'Semua tugas hari ini sudah tuntas',
);

class KandangScreen extends StatefulWidget {
  const KandangScreen({super.key});

  @override
  State<KandangScreen> createState() => _KandangScreenState();
}

class _KandangScreenState extends State<KandangScreen>
    with WidgetsBindingObserver {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  String _greeting() {
    final user = context.read<app.AuthProvider>().currentUser;
    final name = user?.displayName;
    if (name != null && name.trim().isNotEmpty) return 'Halo, ${name.trim()}';
    final email = user?.email;
    if (email != null && email.contains('@')) {
      return 'Halo, ${email.split('@').first}';
    }
    return 'Halo!';
  }

  void _openForm() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TaskFormScreen()));
  }

  void _openDetail(Task task) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => DetailScreen(initialTask: task)));
  }

  Future<bool> _confirmDelete(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('"${task.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _delete(Task task) async {
    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await provider.deleteTask(task.id);
      messenger.showSnackBar(
        SnackBar(content: Text('"${task.title}" dihapus.')),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final colors = ErgonColors.of(context);
    final todayBadge = DateFormat('EEE, d MMM', 'id_ID').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  todayBadge,
                  style: ErgonTheme.tabular(
                    TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tugas baru'),
      ),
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

    final active = provider.activeTasks;
    final overdue = provider.overdueTasks;
    final completedToday = provider.completedTodayTasks;

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        if (provider.offline) const OfflineBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            _greeting(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: ErgonColors.of(context).ink,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        TodaySummary(
          completedToday: completedToday,
          runningCount: active.length + overdue.length,
          onCreateTask: _openForm,
        ),
        if (active.isEmpty && overdue.isEmpty)
          SizedBox(
            height: 240,
            child: completedToday.isEmpty ? _kandangEmpty : _kandangAllDone,
          ),
        if (active.isNotEmpty) ...[
          SectionHeader(label: 'Berjalan · ${active.length}'),
          ...active.map(_buildDismissible),
        ],
        if (overdue.isNotEmpty) ...[
          SectionHeader(label: 'Terlewat · ${overdue.length}', warning: true),
          ...overdue.map(_buildDismissible),
        ],
      ],
    );
  }

  Widget _buildDismissible(Task task) {
    final colors = ErgonColors.of(context);
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(task),
      onDismissed: (_) => _delete(task),
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: colors.dangerSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.dangerBorder),
        ),
        child: Icon(Icons.delete_outline_rounded, color: colors.danger),
      ),
      child: TaskCard(task: task, onTap: () => _openDetail(task)),
    );
  }
}
