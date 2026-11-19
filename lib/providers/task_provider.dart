import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/subtask.dart';
import '../models/task.dart';
import '../services/notification_service.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();

  List<Task> _tasks = [];
  List<Task> get tasks => List.unmodifiable(_tasks);

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  String? _uid;
  StreamSubscription<TaskSnapshot>? _subscription;

  bool _offline = false;
  bool get offline => _offline;
  Timer? _offlineTimer;

  void listenToTasks(String uid) {
    if (_uid == uid && _subscription != null) return;

    _subscription?.cancel();
    _uid = uid;
    _loading = true;
    _error = null;
    notifyListeners();

    _subscription = _taskService
        .tasksStream(uid)
        .listen(
          (snapshot) {
            _tasks = snapshot.tasks;
            _loading = false;
            _error = null;
            notifyListeners();
            _updateOffline(snapshot.fromCache);
          },
          onError: (Object e) {
            _error = 'Gagal memuat tugas: $e';
            _loading = false;
            notifyListeners();
          },
        );

    unawaited(_syncNotifications(uid));
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _offlineTimer?.cancel();
    _offlineTimer = null;
    _offline = false;
    _uid = null;
    _tasks = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }

  void _updateOffline(bool fromCache) {
    _offlineTimer?.cancel();
    if (!fromCache) {
      if (_offline) {
        _offline = false;
        notifyListeners();
      }
      return;
    }
    _offlineTimer = Timer(const Duration(seconds: 4), () {
      if (_offline) return;
      _offline = true;
      notifyListeners();
    });
  }

  String newSubtaskId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(10000)}';

  List<Task> get coopTasks {
    final list = _tasks.where((t) => !t.isHatched).toList();
    list.sort((a, b) {
      final aDue = a.dueAt;
      final bDue = b.dueAt;
      if (aDue == null && bDue == null) {
        return b.priority.compareTo(a.priority);
      }
      if (aDue == null) return 1;
      if (bDue == null) return -1;
      final byDue = aDue.compareTo(bDue);
      if (byDue != 0) return byDue;
      return b.priority.compareTo(a.priority);
    });
    return List.unmodifiable(list);
  }

  List<Task> get activeTasks =>
      coopTasks.where((task) => !task.isRotten).toList();

  List<Task> get overdueTasks =>
      coopTasks.where((task) => task.isRotten).toList();

  List<Task> get completedTodayTasks {
    final now = DateTime.now();
    final list = _tasks.where((task) {
      final hatchedAt = task.hatchedAt;
      return hatchedAt != null && _isSameDay(hatchedAt, now);
    }).toList();
    list.sort((a, b) => b.hatchedAt!.compareTo(a.hatchedAt!));
    return List.unmodifiable(list);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<String> addTask(Task task) {
    return _taskService.addTask(_requireUid(), task);
  }

  Future<void> updateTask(Task task) {
    return _taskService.updateTask(_requireUid(), task);
  }

  Future<void> deleteTask(String taskId) async {
    final task = _requireTask(taskId);
    await _taskService.deleteTask(_requireUid(), taskId);
    try {
      await NotificationService.instance.cancel(task);
    } catch (_) {}
  }

  Future<void> addSubtask(String taskId, String title) async {
    final task = _requireTask(taskId);
    final trimmed = title.trim();
    if (trimmed.isEmpty || trimmed.length > 60) {
      throw StateError('Judul subtask harus 1 sampai 60 karakter.');
    }
    if (task.subtasks.length >= 10) {
      throw StateError('Satu tugas maksimal 10 subtask.');
    }
    final subtask = Subtask(id: newSubtaskId(), title: trimmed);
    await updateTask(task.copyWith(subtasks: [...task.subtasks, subtask]));
  }

  Future<void> toggleSubtask(String taskId, String subtaskId) async {
    final task = _requireTask(taskId);
    final updatedSubtasks = task.subtasks
        .map((s) => s.id == subtaskId ? s.copyWith(done: !s.done) : s)
        .toList();
    await updateTask(task.copyWith(subtasks: updatedSubtasks));
  }

  Future<void> deleteSubtask(String taskId, String subtaskId) async {
    final task = _requireTask(taskId);
    final updatedSubtasks = task.subtasks
        .where((s) => s.id != subtaskId)
        .toList();
    await updateTask(task.copyWith(subtasks: updatedSubtasks));
  }

  Future<void> hatchTask(String taskId) async {
    final task = _requireTask(taskId);
    if (task.isHatched) return;
    final updated = task.copyWith(hatchedAt: DateTime.now());
    await updateTask(updated);
    try {
      await NotificationService.instance.cancel(updated);
    } catch (_) {}
  }

  int generateNotifId() {
    final used = _tasks.map((t) => t.notifId).toSet();
    final random = Random();
    int id;
    do {
      id = random.nextInt(99000) * 10;
    } while (used.contains(id));
    return id;
  }

  Future<void> _syncNotifications(String uid) async {
    try {
      final tasks = await _taskService.getTasks(uid);
      if (_uid != uid) return;
      await NotificationService.instance.rescheduleAll(tasks);
    } catch (_) {}
  }

  Task _requireTask(String taskId) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) {
      throw StateError('Tugas tidak ditemukan: $taskId');
    }
    return _tasks[index];
  }

  String _requireUid() {
    final uid = _uid;
    if (uid == null) {
      throw StateError('listenToTasks(uid) belum dipanggil');
    }
    return uid;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _offlineTimer?.cancel();
    super.dispose();
  }
}
