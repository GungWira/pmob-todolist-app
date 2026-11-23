import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/egg_widget.dart';
import '../widgets/hatch_animation.dart';
import 'task_form_screen.dart';

class DetailScreen extends StatefulWidget {
  final Task initialTask;

  const DetailScreen({super.key, required this.initialTask});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _subtaskController = TextEditingController();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    if (!widget.initialTask.isHatched) {
      _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _subtaskController.dispose();
    super.dispose();
  }

  void _addSubtask(Task task) {
    if (task.isHatched) return;
    final text = _subtaskController.text.trim();
    if (text.isEmpty || task.subtasks.length >= 10) return;

    context.read<TaskProvider>().addSubtask(task.id, text);
    _subtaskController.clear();
  }

  void _confirmComplete(Task task) {
    final hasUnfinished = task.subtasks.any((s) => !s.done);
    if (!hasUnfinished) {
      _executeComplete(task);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selesaikan Tugas?'),
        content: const Text(
          'Masih ada subtask yang belum selesai. Tetap tandai tugas ini selesai?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _executeComplete(task);
            },
            child: const Text('Selesaikan'),
          ),
        ],
      ),
    );
  }

  Future<void> _executeComplete(Task task) async {
    final messenger = ScaffoldMessenger.of(context);
    final isLate = task.dueAt != null && DateTime.now().isAfter(task.dueAt!);

    try {
      await context.read<TaskProvider>().hatchTask(task.id);
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyelesaikan tugas: $e')),
      );
      return;
    }
    if (!mounted) return;

    HatchAnimationDialog.show(
      context,
      title: task.title,
      duration: task.incubationDuration,
      isLate: isLate,
      onDismiss: () {
        if (mounted) Navigator.of(context).pop();
      },
    );
  }

  String _statusLabel(Task task) {
    if (task.isLateHatch) return 'Selesai terlambat';
    if (task.isHatched) return 'Selesai';
    if (task.isRotten) return 'Terlewat';
    return 'Sedang berjalan';
  }

  Color _statusColor(Task task, ColorScheme scheme) {
    if (task.isLateHatch) return Colors.brown;
    if (task.isHatched) return Colors.green;
    if (task.isRotten) return scheme.error;
    return scheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final task = provider.tasks.firstWhere(
      (t) => t.id == widget.initialTask.id,
      orElse: () => widget.initialTask,
    );
    final completedCount = task.subtasks.where((s) => s.done).length;
    final dateFormat = DateFormat('d MMM yyyy, HH:mm', 'id_ID');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
        actions: [
          if (!task.isHatched)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit tugas',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: EggWidget(
              crackStage: task.crackStage,
              isRotten: task.isRotten,
              isHatched: task.isHatched,
              size: 130,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              task.title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              label: Text(
                _statusLabel(task),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              backgroundColor: _statusColor(task, scheme),
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _infoRow('Dibuat', dateFormat.format(task.createdAt)),
                  if (task.dueAt != null)
                    _infoRow('Deadline', _deadlineLabel(task, dateFormat)),
                  if (task.hatchedAt != null)
                    _infoRow(
                      'Selesai pada',
                      dateFormat.format(task.hatchedAt!),
                    ),
                  _infoRow('Prioritas', task.priorityLabel),
                  _infoRow('Lama dikerjakan', task.incubationLabel),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtask',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                '$completedCount/${task.subtasks.length}',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: task.subtasks.isEmpty ? 0 : task.subtaskProgress,
            backgroundColor: Colors.orange.shade50,
            valueColor: const AlwaysStoppedAnimation(Colors.orange),
          ),
          const SizedBox(height: 12),
          if (!task.isHatched && task.subtasks.length < 10)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subtaskController,
                    maxLength: 60,
                    decoration: const InputDecoration(
                      hintText: 'Tambah subtask...',
                      counterText: '',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addSubtask(task),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.orange),
                  onPressed: () => _addSubtask(task),
                ),
              ],
            ),
          const SizedBox(height: 8),
          if (task.subtasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Tidak ada subtask.',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ),
          ...task.subtasks.map(
            (sub) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Checkbox(
                value: sub.done,
                onChanged: task.isHatched
                    ? null
                    : (_) => provider.toggleSubtask(task.id, sub.id),
              ),
              title: Text(
                sub.title,
                style: TextStyle(
                  decoration: sub.done ? TextDecoration.lineThrough : null,
                  color: sub.done ? Colors.grey : null,
                ),
              ),
              trailing: task.isHatched
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () => provider.deleteSubtask(task.id, sub.id),
                    ),
            ),
          ),
          const SizedBox(height: 24),
          if (!task.isHatched)
            FilledButton.icon(
              onPressed: () => _confirmComplete(task),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Selesaikan'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
        ],
      ),
    );
  }

  String _deadlineLabel(Task task, DateFormat format) {
    final date = format.format(task.dueAt!);
    final remaining = task.remainingLabel;
    if (task.isHatched || remaining == null) return date;
    return '$date ($remaining)';
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
