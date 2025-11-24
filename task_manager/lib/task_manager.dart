// task_manager.dart
import 'package:task_manager/exceptions.dart';
import 'task.dart';

class TaskManager {
  final List<Task> _tasks = [];
  final Map<String, Task> _taskMap = {};
  final Set<String> _taskIds = {};

  List<Task> get allTasks => List.unmodifiable(_tasks);

  // 1. เพิ่ม Task (มีอยู่แล้ว แต่ปรับให้ครบถ้วน)
  void addTask(Task task) {
    if (_taskIds.contains(task.id)) {
      throw DuplicateTaskException(task.id);
    }
    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
  }

  // 2. แก้ไข Task (Feature ใหม่)
  void editTask(String id, {String? title, String? description, DateTime? dueDate, bool? isCompleted}) {
    final task = _taskMap[id];
    if (task == null) {
      throw TaskNotFoundException(id);
    }

    // อัปเดตเฉพาะค่าที่ส่งมา (ถ้าเป็น null คือไม่แก้)
    if (title != null && title.isNotEmpty) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;
  }

  // 3. ค้นหา Task ตาม Title (Feature ใหม่)
  List<Task> searchTasks(String query) {
    if (query.isEmpty) return allTasks;
    
    return _tasks.where((task) => 
      task.title.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  // 4. ลบ Task (มีอยู่แล้ว)
  void removeTask(String id) {
    final task = _taskMap[id];
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
  }

  // Helper เพื่อโหลดข้อมูลกลับเข้า Manager
  void loadTasks(List<Task> tasks) {
    _tasks.clear();
    _taskMap.clear();
    _taskIds.clear();
    for (var task in tasks) {
      addTask(task);
    }
  }
}