class Subtask {
  final String id;
  final String title;
  final bool done;

  Subtask({
    required this.id,
    required this.title,
    this.done = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'done': done,
    };
  }

  factory Subtask.fromMap(Map<String, dynamic> map) {
    return Subtask(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      done: map['done'] ?? false,
    );
  }

  Subtask copyWith({String? id, String? title, bool? done}) {
    return Subtask(
      id: id ?? this.id,
      title: title ?? this.title,
      done: done ?? this.done,
    );
  }
}
