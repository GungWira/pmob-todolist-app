import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TitleField extends StatelessWidget {
  final TextEditingController controller;

  const TitleField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLength: 60,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Judul tugas',
        hintText: 'Misalnya: Kerjakan laporan STQA',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        final text = (value ?? '').trim();
        if (text.isEmpty) return 'Judul tugas tidak boleh kosong.';
        if (text.length > 60) return 'Maksimal 60 karakter.';
        return null;
      },
    );
  }
}

class DeadlineTile extends StatelessWidget {
  final DateTime? dueAt;
  final VoidCallback onPick;
  final VoidCallback onClear;

  const DeadlineTile({
    super.key,
    required this.dueAt,
    required this.onPick,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final due = dueAt;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event),
      title: const Text('Deadline'),
      subtitle: Text(
        due == null
            ? 'Tidak diisi'
            : DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(due),
      ),
      trailing: due == null
          ? null
          : IconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Hapus deadline',
              onPressed: onClear,
            ),
      onTap: onPick,
    );
  }
}

class ReminderDropdown extends StatelessWidget {
  static const options = <int?>[null, 5, 10, 30, 60];

  final int? value;
  final bool enabled;
  final ValueChanged<int?> onChanged;

  const ReminderDropdown({
    super.key,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int?>(
          initialValue: value,
          decoration: const InputDecoration(
            labelText: 'Pengingat sebelum deadline',
            border: OutlineInputBorder(),
          ),
          items: options
              .map(
                (minutes) => DropdownMenuItem<int?>(
                  value: minutes,
                  child: Text(
                    minutes == null ? 'Tidak ada' : '$minutes menit sebelum',
                  ),
                ),
              )
              .toList(),
          onChanged: enabled ? onChanged : null,
        ),
        if (!enabled)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Pengingat hanya bisa dipilih bila deadline diisi.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class PriorityPicker extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const PriorityPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Prioritas', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Kecil')),
            ButtonSegment(value: 1, label: Text('Sedang')),
            ButtonSegment(value: 2, label: Text('Besar')),
          ],
          selected: {value},
          onSelectionChanged: (values) => onChanged(values.first),
        ),
      ],
    );
  }
}

class SubtaskInputList extends StatelessWidget {
  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const SubtaskInputList({
    super.key,
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subtask awal (opsional)',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < controllers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controllers[i],
                    maxLength: 60,
                    decoration: InputDecoration(
                      labelText: 'Subtask ${i + 1}',
                      counterText: '',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'Hapus subtask',
                  onPressed: () => onRemove(i),
                ),
              ],
            ),
          ),
        if (controllers.length < 10)
          TextButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Tambah subtask'),
          )
        else
          Text(
            'Satu tugas maksimal 10 subtask.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
