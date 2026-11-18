import 'package:cloud_firestore/cloud_firestore.dart';
import 'subtask.dart';

class Task {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime? dueAt;
  final int? reminderMinutes;
  final int priority;
  final DateTime? hatchedAt;
  final int notifId;
  final List<Subtask> subtasks;

  Task({
    required this.id,
    required this.title,
    required this.createdAt,
    this.dueAt,
    this.reminderMinutes,
    this.priority = 1,
    this.hatchedAt,
    required this.notifId,
    this.subtasks = const [],
  });

  bool get isHatched => hatchedAt != null;

  bool get isRotten =>
      !isHatched && dueAt != null && DateTime.now().isAfter(dueAt!);

  bool get isLateHatch =>
      isHatched && dueAt != null && hatchedAt!.isAfter(dueAt!);

  bool get isIncubating => !isHatched && !isRotten;

  double get subtaskProgress {
    if (subtasks.isEmpty) return 0;
    return subtasks.where((s) => s.done).length / subtasks.length;
  }

  int get crackStage {
    if (subtasks.isEmpty) return 0;
    final progress = subtaskProgress;
    if (progress == 0) return 0;
    if (progress < 0.5) return 1;
    if (progress < 1.0) return 2;
    return 3;
  }

  Duration get incubationDuration {
    final end = hatchedAt ?? DateTime.now();
    return end.difference(createdAt);
  }

  String get incubationLabel => formatDuration(incubationDuration);

  String? get remainingLabel {
    final due = dueAt;
    if (due == null) return null;
    final remaining = due.difference(DateTime.now());
    if (remaining.isNegative) return 'Lewat deadline';
    return '${formatDuration(remaining)} lagi';
  }

  String get priorityLabel => switch (priority) {
    0 => 'Kecil',
    2 => 'Besar',
    _ => 'Sedang',
  };

  static String formatDuration(Duration duration) {
    if (duration.isNegative) return '0 mnt';
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    if (days > 0) return hours > 0 ? '$days h $hours j' : '$days h';
    if (hours > 0) return minutes > 0 ? '$hours j $minutes mnt' : '$hours j';
    return '$minutes mnt';
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'createdAt': Timestamp.fromDate(createdAt),
      'dueAt': dueAt != null ? Timestamp.fromDate(dueAt!) : null,
      'reminderMinutes': reminderMinutes,
      'priority': priority,
      'hatchedAt': hatchedAt != null ? Timestamp.fromDate(hatchedAt!) : null,
      'notifId': notifId,
      'subtasks': subtasks.map((s) => s.toMap()).toList(),
    };
  }

  factory Task.fromMap(String id, Map<String, dynamic> map) {
    return Task(
      id: id,
      title: map['title'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      dueAt: map['dueAt'] != null ? (map['dueAt'] as Timestamp).toDate() : null,
      reminderMinutes: map['reminderMinutes'],
      priority: map['priority'] ?? 1,
      hatchedAt: map['hatchedAt'] != null
          ? (map['hatchedAt'] as Timestamp).toDate()
          : null,
      notifId: map['notifId'] ?? 0,
      subtasks: map['subtasks'] != null
          ? (map['subtasks'] as List)
                .map((s) => Subtask.fromMap(s as Map<String, dynamic>))
                .toList()
          : [],
    );
  }

  Task copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? dueAt,
    int? reminderMinutes,
    int? priority,
    DateTime? hatchedAt,
    int? notifId,
    List<Subtask>? subtasks,
    bool clearDueAt = false,
    bool clearHatchedAt = false,
    bool clearReminderMinutes = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
      reminderMinutes: clearReminderMinutes
          ? null
          : (reminderMinutes ?? this.reminderMinutes),
      priority: priority ?? this.priority,
      hatchedAt: clearHatchedAt ? null : (hatchedAt ?? this.hatchedAt),
      notifId: notifId ?? this.notifId,
      subtasks: subtasks ?? this.subtasks,
    );
  }
}
