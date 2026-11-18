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

  @override
  void dispose() {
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

  void _confirmHatch(Task task) {
    final hasUnfinished = task.subtasks.any((s) => !s.done);
    if (!hasUnfinished) {
      _executeHatch(task);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tetaskan Sekarang?'),
        content: const Text(
          'Masih ada subtask belum selesai. Tetap ingin menetaskan telur ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _executeHatch(task);
            },
            child: const Text('Tetaskan'),
          ),
        ],
      ),
    );
  }

  void _executeHatch(Task task) {
    context.read<TaskProvider>().hatchTask(task.id);
    HatchAnimationDialog.show(
      context,
      title: task.title,
      duration: task.incubationDuration,
      isLate: task.isLateHatch,
      onDismiss: () {
        if (mounted) Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final task = provider.tasks.firstWhere(
      (t) => t.id == widget.initialTask.id,
      orElse: () => widget.initialTask,
    );
    final completedCount = task.subtasks.where((s) => s.done).length;
    final dateFormat = DateFormat('d MMM yyyy, HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
        actions: [
          if (!task.isHatched)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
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
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _infoRow('Dibuat', dateFormat.format(task.createdAt)),
                  if (task.dueAt != null)
                    _infoRow(
                      'Deadline',
                      '${dateFormat.format(task.dueAt!)} (${task.remainingLabel ?? ""})',
                    ),
                  _infoRow('Prioritas', task.priorityLabel),
                  _infoRow(
                    task.isHatched ? 'Lama Mengeram' : 'Sedang Dierami',
                    task.incubationLabel,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtask (Retakan Cangkang)',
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
              onPressed: () => _confirmHatch(task),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Tetaskan'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
        ],
      ),
    );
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
