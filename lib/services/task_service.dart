import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskSnapshot {
  final List<Task> tasks;
  final bool fromCache;

  const TaskSnapshot({required this.tasks, required this.fromCache});
}

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _tasksRef(String uid) =>
      _firestore.collection('users').doc(uid).collection('tasks');

  Stream<TaskSnapshot> tasksStream(String uid) {
    return _tasksRef(uid).orderBy('createdAt').snapshots().map((snapshot) {
      final tasks = snapshot.docs
          .map((doc) => Task.fromMap(doc.id, doc.data()))
          .toList();
      return TaskSnapshot(
        tasks: tasks,
        fromCache: snapshot.metadata.isFromCache,
      );
    });
  }

  Future<List<Task>> getTasks(String uid) async {
    final snapshot = await _tasksRef(uid).orderBy('createdAt').get();
    return snapshot.docs
        .map((doc) => Task.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<String> addTask(String uid, Task task) async {
    final doc = await _tasksRef(uid).add(task.toMap());
    return doc.id;
  }

  Future<void> updateTask(String uid, Task task) {
    return _tasksRef(uid).doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String uid, String taskId) {
    return _tasksRef(uid).doc(taskId).delete();
  }
}
