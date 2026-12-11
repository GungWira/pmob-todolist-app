import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subtask.dart';
import '../models/task.dart';
import '../providers/settings_provider.dart';
import '../providers/task_provider.dart';
import '../services/notification_service.dart';
import '../theme/ergon_theme.dart';
import '../widgets/task_form_fields.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subtaskControllers = <TextEditingController>[];
  late final TextEditingController _titleController;
  DateTime? _dueAt;
  int? _reminderMinutes;
  int _priority = 1;
  bool _saving = false;

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _dueAt = task?.dueAt;
    _reminderMinutes = task == null
        ? context.read<SettingsProvider>().defaultReminderMinutes
        : task.reminderMinutes;
    _priority = task?.priority ?? 1;
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final controller in _subtaskControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final base = _dueAt ?? now.add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: base.isBefore(now) ? now : base,
      firstDate: _isEdit ? now.subtract(const Duration(days: 365)) : now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (time == null || !mounted) return;
    setState(() {
      _dueAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
    await _askNotificationPermission();
  }

  Future<void> _askNotificationPermission() async {
    final settings = context.read<SettingsProvider>();
    final notif = NotificationService.instance;
    if (settings.notificationPrompted || notif.hasPromptedPermission) return;

    try {
      if (await notif.areNotificationsEnabled()) {
        notif.markPermissionPrompted();
        await settings.markNotificationPrompted();
        return;
      }
    } catch (_) {}

    if (!mounted) return;
    notif.markPermissionPrompted();
    await settings.markNotificationPrompted();
    if (!mounted) return;

    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Izinkan notifikasi?'),
        content: const Text(
          'Aplikasi perlu izin notifikasi untuk mengingatkanmu sebelum '
          'deadline dan saat tugas sudah waktunya dikerjakan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Izinkan'),
          ),
        ],
      ),
    );
    if (proceed != true) return;
    try {
      await notif.requestPermission();
    } catch (_) {}
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final due = _dueAt;
    if (!_isEdit && due != null && !due.isAfter(DateTime.now())) {
      _snack('Deadline harus di masa depan.');
      return;
    }

    setState(() => _saving = true);
    final provider = context.read<TaskProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final Task saved;
      if (_isEdit) {
        saved = widget.task!.copyWith(
          title: _titleController.text.trim(),
          dueAt: due,
          clearDueAt: due == null,
          reminderMinutes: _reminderMinutes,
          clearReminderMinutes: _reminderMinutes == null,
          priority: _priority,
        );
        await provider.updateTask(saved);
      } else {
        final draft = Task(
          id: '',
          title: _titleController.text.trim(),
          createdAt: DateTime.now(),
          dueAt: due,
          reminderMinutes: _reminderMinutes,
          priority: _priority,
          notifId: provider.generateNotifId(),
          subtasks: _subtaskControllers
              .map((c) => c.text.trim())
              .where((title) => title.isNotEmpty)
              .map(
                (title) => Subtask(id: provider.newSubtaskId(), title: title),
              )
              .toList(),
        );
        saved = draft.copyWith(id: await provider.addTask(draft));
      }

      final note = _scheduleNote(saved);
      try {
        await NotificationService.instance.schedule(saved);
      } catch (_) {}

      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            note == null ? 'Tugas disimpan.' : 'Tugas disimpan. $note',
          ),
          duration: note == null
              ? const Duration(seconds: 2)
              : const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack('Gagal menyimpan: $e');
    }
  }

  String? _scheduleNote(Task task) {
    final due = task.dueAt;
    if (due == null) return null;
    if (!due.isAfter(DateTime.now())) {
      return 'Deadline sudah lewat, jadi tidak ada notifikasi yang dijadwalkan.';
    }
    if (NotificationService.instance.isReminderMissed(task)) {
      return 'Waktu pengingat sudah lewat, jadi hanya notifikasi deadline '
          'yang dijadwalkan.';
    }
    return null;
  }

  void _snack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = ErgonColors.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Tugas' : 'Tugas Baru'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: colors.brandSoft,
                foregroundColor: colors.brand,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                minimumSize: const Size(0, 36),
                shape: const StadiumBorder(),
              ),
              child: const Text('Simpan', style: TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            TitleField(controller: _titleController),
            const SizedBox(height: 12),
            DeadlineTile(
              dueAt: _dueAt,
              onPick: _pickDeadline,
              onClear: () => setState(() {
                _dueAt = null;
                _reminderMinutes = null;
              }),
            ),
            const SizedBox(height: 14),
            ReminderDropdown(
              value: _reminderMinutes,
              enabled: _dueAt != null,
              onChanged: (value) => setState(() => _reminderMinutes = value),
            ),
            const SizedBox(height: 16),
            PriorityPicker(
              value: _priority,
              onChanged: (value) => setState(() => _priority = value),
            ),
            if (!_isEdit) ...[
              const SizedBox(height: 22),
              SubtaskInputList(
                controllers: _subtaskControllers,
                onAdd: () => setState(
                  () => _subtaskControllers.add(TextEditingController()),
                ),
                onRemove: (index) => setState(
                  () => _subtaskControllers.removeAt(index).dispose(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
