import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/task.dart';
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
  StreamSubscription<List<Task>>? _subscription;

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
          (tasks) {
            _tasks = tasks;
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (Object e) {
            _error = 'Gagal memuat telur: $e';
            _loading = false;
            notifyListeners();
          },
        );
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _uid = null;
    _tasks = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }

  Future<String> addTask(Task task) {
    return _taskService.addTask(_requireUid(), task);
  }

  Future<void> updateTask(Task task) {
    return _taskService.updateTask(_requireUid(), task);
  }

  Future<void> deleteTask(String taskId) {
    return _taskService.deleteTask(_requireUid(), taskId);
  }

  int generateNotifId() => Random().nextInt(100000);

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
    super.dispose();
  }
}
