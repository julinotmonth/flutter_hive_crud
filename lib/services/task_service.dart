import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';

class TaskService {
  static const String _boxName = 'tasks';
  Box<Task> get _box => Hive.box<Task>(_boxName);

  Future<void> addTask(Task task) async => await _box.put(task.id, task);
  
  List<Task> getAllTasks() => _box.values.toList();
  
  Task? getTaskById(String id) => _box.get(id);
  
  List<Task> getCompletedTasks() => _box.values.where((t) => t.isCompleted).toList();
  
  List<Task> getPendingTasks() => _box.values.where((t) => !t.isCompleted).toList();

  Future<void> updateTask(Task task) async => await _box.put(task.id, task);

  Future<void> toggleTaskCompletion(String id) async {
    final task = _box.get(id);
    if (task != null) {
      task.isCompleted = !task.isCompleted;
      await task.save();
    }
  }

  Future<void> deleteTask(String id) async => await _box.delete(id);
  
  Future<void> deleteAllTasks() async => await _box.clear();

  List<Task> searchTasks(String query) {
    return _box.values.where((t) =>
        t.title.toLowerCase().contains(query.toLowerCase()) ||
        t.description.toLowerCase().contains(query.toLowerCase())).toList();
  }

  Map<String, int> getTaskStatistics() {
    final all = getAllTasks();
    return {
      'total': all.length,
      'completed': all.where((t) => t.isCompleted).length,
      'pending': all.where((t) => !t.isCompleted).length,
    };
  }
}
