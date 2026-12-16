import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/ergon_theme.dart';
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
    if (!task.subtasks.any((s) => !s.done)) {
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

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    final provider = context.watch<TaskProvider>();
    final task = provider.tasks.firstWhere(
      (t) => t.id == widget.initialTask.id,
      orElse: () => widget.initialTask,
    );
    final completedCount = task.subtasks.where((s) => s.done).length;
    final dateFormat = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          _buildHero(task, colors),
          const SizedBox(height: 16),
          _buildMetadataCard(task, dateFormat, colors),
          const SizedBox(height: 20),
          _buildSubtaskHeader(task, completedCount, colors),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 7,
              value: task.subtasks.isEmpty ? 0 : task.subtaskProgress,
              backgroundColor: colors.surfaceMuted,
              valueColor: AlwaysStoppedAnimation(colors.brand),
            ),
          ),
          const SizedBox(height: 12),
          if (!task.isHatched && task.subtasks.length < 10)
            _buildAddSubtaskRow(task, colors),
          if (task.subtasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Tidak ada subtask.',
                style: TextStyle(color: colors.inkMuted, fontSize: 13),
              ),
            )
          else
            ...task.subtasks.map(
              (sub) => _buildSubtaskTile(task, sub, provider, colors),
            ),
          if (!task.isHatched) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _confirmComplete(task),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Selesaikan'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHero(Task task, ErgonColors colors) {
    final (label, fg, bg) = _statusStyle(task, colors);
    return Column(
      children: [
        EggWidget(
          crackStage: task.crackStage,
          isRotten: task.isRotten,
          isHatched: task.isHatched,
          size: 108,
        ),
        const SizedBox(height: 12),
        Text(
          task.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: colors.ink,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataCard(
    Task task,
    DateFormat dateFormat,
    ErgonColors colors,
  ) {
    final (pFg, pBg) = _priorityColors(task.priority, colors);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          _infoRow('Dibuat', dateFormat.format(task.createdAt), colors),
          if (task.dueAt != null)
            _infoRow(
              'Deadline',
              _deadlineLabel(task, dateFormat),
              colors,
              valueColor: task.isRotten ? colors.danger : null,
            ),
          if (task.hatchedAt != null)
            _infoRow(
              'Selesai pada',
              dateFormat.format(task.hatchedAt!),
              colors,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Prioritas',
                  style: TextStyle(color: colors.inkMuted, fontSize: 13),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: pBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    task.priorityLabel,
                    style: TextStyle(
                      color: pFg,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _infoRow(
            'Lama dikerjakan',
            task.incubationLabel,
            colors,
            tabular: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSubtaskHeader(
    Task task,
    int completedCount,
    ErgonColors colors,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Subtask',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: colors.ink,
          ),
        ),
        Text(
          '$completedCount/${task.subtasks.length}',
          style: ErgonTheme.tabular(
            TextStyle(
              color: colors.inkMuted,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddSubtaskRow(Task task, ErgonColors colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _subtaskController,
              maxLength: 60,
              decoration: const InputDecoration(
                hintText: 'Tambah subtask...',
                counterText: '',
                isDense: true,
              ),
              onSubmitted: (_) => _addSubtask(task),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: () => _addSubtask(task),
            style: IconButton.styleFrom(
              backgroundColor: colors.brand,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtaskTile(
    Task task,
    dynamic sub,
    TaskProvider provider,
    ErgonColors colors,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        leading: Checkbox(
          value: sub.done,
          activeColor: colors.brand,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          onChanged: task.isHatched
              ? null
              : (_) => provider.toggleSubtask(task.id, sub.id),
        ),
        title: Text(
          sub.title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: sub.done ? FontWeight.w500 : FontWeight.w600,
            decoration: sub.done ? TextDecoration.lineThrough : null,
            color: sub.done ? colors.inkMuted : colors.ink,
          ),
        ),
        trailing: task.isHatched
            ? null
            : IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: colors.inkMuted,
                ),
                onPressed: () => provider.deleteSubtask(task.id, sub.id),
              ),
      ),
    );
  }

  (String, Color, Color) _statusStyle(Task task, ErgonColors colors) {
    if (task.isLateHatch) {
      return ('Selesai terlambat', colors.warning, colors.warningSoft);
    }
    if (task.isHatched) {
      return ('Selesai', colors.success, colors.successSoft);
    }
    if (task.isRotten) {
      return ('Terlewat', colors.danger, colors.dangerSoft);
    }
    return ('Sedang berjalan', colors.brand, colors.brandSoft);
  }

  (Color, Color) _priorityColors(int priority, ErgonColors colors) {
    switch (priority) {
      case 2:
        return (colors.danger, colors.dangerSoft);
      case 1:
        return (colors.warning, colors.warningSoft);
      default:
        return (colors.success, colors.successSoft);
    }
  }

  String _deadlineLabel(Task task, DateFormat format) {
    final date = format.format(task.dueAt!);
    final remaining = task.remainingLabel;
    if (task.isHatched || remaining == null) return date;
    return '$date ($remaining)';
  }

  Widget _infoRow(
    String label,
    String value,
    ErgonColors colors, {
    bool tabular = false,
    Color? valueColor,
  }) {
    final baseStyle = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 13,
      color: valueColor ?? colors.ink,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: colors.inkMuted, fontSize: 13)),
          Text(
            value,
            style: tabular ? ErgonTheme.tabular(baseStyle) : baseStyle,
          ),
        ],
      ),
    );
  }
}
