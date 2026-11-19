import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/task_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/offline_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/task_card.dart';
import '../widgets/today_summary.dart';
import 'detail_screen.dart';
import 'task_form_screen.dart';

const _kandangEmpty = EmptyState(
  emoji: '🪹',
  message: 'Belum ada tugas, tambah tugas pertamamu',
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

    return Scaffold(
      appBar: AppBar(title: const Text('Tugas')),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            _greeting(),
            style: Theme.of(context).textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (completedToday.isNotEmpty ||
            active.isNotEmpty ||
            overdue.isNotEmpty)
          TodaySummary(
            completedToday: completedToday,
            runningCount: active.length + overdue.length,
          ),
        if (active.isEmpty && overdue.isEmpty)
          const SizedBox(height: 320, child: _kandangEmpty),
        if (active.isNotEmpty) ...[
          const SectionHeader(label: 'Berjalan'),
          ...active.map(_buildDismissible),
        ],
        if (overdue.isNotEmpty) ...[
          const SectionHeader(label: 'Terlewat', warning: true),
          ...overdue.map(_buildDismissible),
        ],
      ],
    );
  }

  Widget _buildDismissible(Task task) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(task),
      onDismissed: (_) => _delete(task),
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      child: TaskCard(task: task, onTap: () => _openDetail(task)),
    );
  }
}
