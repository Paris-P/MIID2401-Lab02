import 'package:task_manager/result.dart';

import 'task.dart';
import 'exceptions.dart';

class TaskManager {
  get _taskIds => null;

  get _taskMap => null;

  get allTasks => null;

  // ... existing code ...

  // Add task with exception on duplicate
  void addTaskOrThrow(Task task) {
    if (_taskIds.contains(task.id)) {
      throw DuplicateTaskException(task.id);
    }

    // Validate task data
    if (task.title.trim().isEmpty) {
      throw InvalidTaskDataException('title', 'Title cannot be empty');
    }

    _taskIds.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
  }

  // Remove task with exception if not found
  void removeTaskOrThrow(String id) {
    if (!_taskIds.contains(id)) {
      throw TaskNotFoundException(id);
    }

    final task = _taskMap[id]!;
    _taskIds.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
  }

  // Get task with exception if not found
  Task getTaskOrThrow(String id) {
    final task = _taskMap[id];
    if (task == null) {
      throw TaskNotFoundException(id);
    }
    return task;
  }

  void addTask(task) {}

  // Add task returning Result
  Result<Task> addTaskSafe(Task task) {
    try {
      if (_taskIds.contains(task.id)) {
        return Failure('Task with ID "${task.id}" already exists');
      }

      if (task.title.trim().isEmpty) {
        return Failure('Task title cannot be empty');
      }

      _taskIds.add(task);
      _taskMap[task.id] = task;
      _taskIds.add(task.id);
      return Success(task);
    } catch (e) {
      return Failure('Failed to add task: $e');
    }
  }

  // Remove task returning Result
  Result<String> removeTaskSafe(String id) {
    try {
      if (!_taskIds.contains(id)) {
        return Failure('Task with ID "$id" not found');
      }

      final task = _taskMap[id]!;
      _taskIds.remove(task);
      _taskMap.remove(id);
      _taskIds.remove(id);
      return Success('Task removed successfully');
    } catch (e) {
      return Failure('Failed to remove task: $e');
    }
  }

  // Find task returning Result
  Result<Task> findTaskSafe(String id) {
    final task = _taskMap[id];
    if (task == null) {
      return Failure('Task with ID "$id" not found');
    }
    return Success(task);
  }
}
