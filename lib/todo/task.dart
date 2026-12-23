import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Priority { low, medium, high }

enum TaskFilter { all, active, done }

enum TaskSort { deadline, priority }

class Task {
  const Task({
    required this.id,
    required this.title,
    this.note = '',
    this.priority = Priority.medium,
    this.deadline,
    this.done = false,
  });

  final String id;
  final String title;
  final String note;
  final Priority priority;
  final DateTime? deadline;
  final bool done;

  bool get isOverdue {
    final value = deadline;
    return !done && value != null && value.isBefore(DateTime.now());
  }

  Task copyWith({bool? done}) {
    return Task(
      id: id,
      title: title,
      note: note,
      priority: priority,
      deadline: deadline,
      done: done ?? this.done,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'priority': priority.name,
    'deadline': deadline?.toIso8601String(),
    'done': done,
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    final deadline = json['deadline'] as String?;
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      note: json['note'] as String? ?? '',
      priority: Priority.values.byName(json['priority'] as String? ?? 'medium'),
      deadline: deadline == null ? null : DateTime.parse(deadline),
      done: json['done'] as bool? ?? false,
    );
  }
}

class TaskStore extends ChangeNotifier {
  static const _key = 'todo_tasks';

  final List<Task> _tasks = [];
  bool loaded = false;
  TaskFilter filter = TaskFilter.all;
  TaskSort sort = TaskSort.deadline;

  static String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  int get total => _tasks.length;

  int get doneCount => _tasks.where((task) => task.done).length;

  int get overdueCount => _tasks.where((task) => task.isOverdue).length;

  List<Task> get visible {
    final list = _tasks.where((task) {
      return switch (filter) {
        TaskFilter.all => true,
        TaskFilter.active => !task.done,
        TaskFilter.done => task.done,
      };
    }).toList();
    list.sort(_compare);
    return list;
  }

  int _compare(Task a, Task b) {
    if (a.done != b.done) return a.done ? 1 : -1;
    final byPriority = b.priority.index.compareTo(a.priority.index);
    final byDeadline = _compareDeadline(a.deadline, b.deadline);
    if (sort == TaskSort.priority) {
      return byPriority != 0 ? byPriority : byDeadline;
    }
    return byDeadline != 0 ? byDeadline : byPriority;
  }

  static int _compareDeadline(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final data = jsonDecode(raw) as List<dynamic>;
      _tasks
        ..clear()
        ..addAll(data.map((e) => Task.fromJson(e as Map<String, dynamic>)));
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final data = _tasks.map((task) => task.toJson()).toList();
    await prefs.setString(_key, jsonEncode(data));
  }

  void add(Task task) {
    _tasks.add(task);
    _save();
  }

  void update(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
    _save();
  }

  void toggle(Task task) => update(task.copyWith(done: !task.done));

  int remove(Task task) {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks.removeAt(index);
      _save();
    }
    return index;
  }

  void restore(int index, Task task) {
    _tasks.insert(index.clamp(0, _tasks.length), task);
    _save();
  }

  void clearDone() {
    _tasks.removeWhere((task) => task.done);
    _save();
  }

  void setFilter(TaskFilter value) {
    filter = value;
    notifyListeners();
  }

  void setSort(TaskSort value) {
    sort = value;
    notifyListeners();
  }
}
