import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/ergon_theme.dart';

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
    final colors = ErgonColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(
          Icons.event_rounded,
          color: due == null ? colors.inkMuted : colors.brand,
        ),
        title: Text(
          'Deadline',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: colors.inkSecondary,
          ),
        ),
        subtitle: Text(
          due == null
              ? 'Tidak diisi'
              : DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(due),
          style: TextStyle(
            fontSize: 14,
            fontWeight: due == null ? FontWeight.w500 : FontWeight.w700,
            color: due == null ? colors.inkMuted : colors.brand,
          ),
        ),
        trailing: due == null
            ? Icon(Icons.chevron_right_rounded, color: colors.inkMuted)
            : IconButton(
                icon: Icon(Icons.close_rounded, color: colors.inkMuted),
                tooltip: 'Hapus deadline',
                onPressed: onClear,
              ),
        onTap: onPick,
      ),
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
    final colors = ErgonColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int?>(
          initialValue: value,
          decoration: const InputDecoration(
            labelText: 'Pengingat sebelum deadline',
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
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text(
              'Pengingat hanya bisa dipilih bila deadline diisi.',
              style: TextStyle(fontSize: 12, color: colors.inkMuted),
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
    final colors = ErgonColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Prioritas',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: colors.inkSecondary,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0, label: Text('Kecil')),
              ButtonSegment(value: 1, label: Text('Sedang')),
              ButtonSegment(value: 2, label: Text('Besar')),
            ],
            selected: {value},
            onSelectionChanged: (values) => onChanged(values.first),
          ),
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
    final colors = ErgonColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subtask awal (opsional)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: colors.inkSecondary,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < controllers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: controllers[i],
                    maxLength: 60,
                    decoration: InputDecoration(
                      labelText: 'Subtask ${i + 1}',
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: Icon(
                    Icons.remove_circle_outline_rounded,
                    color: colors.inkMuted,
                  ),
                  tooltip: 'Hapus subtask',
                  onPressed: () => onRemove(i),
                ),
              ],
            ),
          ),
        if (controllers.length < 10)
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onAdd,
              style: FilledButton.styleFrom(
                backgroundColor: colors.brandSoft,
                foregroundColor: colors.brand,
                side: BorderSide(color: colors.brandBorder),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Tambah subtask'),
            ),
          )
        else
          Text(
            'Satu tugas maksimal 10 subtask.',
            style: TextStyle(fontSize: 12, color: colors.inkMuted),
          ),
      ],
    );
  }
}
