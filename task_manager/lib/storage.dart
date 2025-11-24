import 'dart:convert';
import 'dart:io';

import 'package:task_manager/task.dart';

import 'exceptions.dart';

class TaskStorage {
  TaskStorage(String s);

  String? get filePath => null;

  // ... existing code ...

  // Save with proper exception handling
  Future<void> saveTasksOrThrow(List<Task> tasks) async {
    try {
      final file = File(filePath!);
      final jsonList = tasks
          .map(
            (task) => {
              'id': task.id,
              'title': task.title,
              'description': task.description,
              'dueDate': task.dueDate?.toIso8601String(),
              'isCompleted': task.isCompleted,
            },
          )
          .toList();

      final jsonString = JsonEncoder.withIndent(' ').convert(jsonList);
      await file.writeAsString(jsonString);
      print('Saved ${tasks.length} tasks successfully');
    } on FileSystemException catch (e) {
      throw StorageException('save', e.message);
    } on JsonUnsupportedObjectError catch (e) {
      throw StorageException('save', 'Invalid JSON: ${e.unsupportedObject}');
    } catch (e) {
      throw StorageException('save', e.toString());
    }
  }

  // Load with proper exception handling
  Future<List<Task>> loadTasksOrThrow() async {
    try {
      final file = File(filePath!);

      if (!await file.exists()) {
        return []; // Empty list is valid, not an error
      }

      final jsonString = await file.readAsString();
      final jsonList = jsonDecode(jsonString) as List;

      return jsonList.map((json) {
        try {
          return Task(
            id: json['id'] as String,
            title: json['title'] as String,
            description: json['description'] as String? ?? '',
            dueDate: json['dueDate'] != null
                ? DateTime.parse(json['dueDate'] as String)
                : null,
            isCompleted: json['isCompleted'] as bool? ?? false,
          );
        } catch (e) {
          throw StorageException(
            'load',
            'Invalid task data: ${json['id'] ?? 'unknown'}',
          );
        }
      }).toList();
    } on FileSystemException catch (e) {
      throw StorageException('load', e.message);
    } on FormatException catch (e) {
      throw StorageException('load', 'Invalid JSON format: ${e.message}');
    } catch (e) {
      if (e is StorageException) rethrow;
      throw StorageException('load', e.toString());
    }
  }

  Future<dynamic> loadTasks() async {}

  // ignore: strict_top_level_inference
  Future<void> saveTasks(allTasks) async {}

  Future<void> simulateNetworkDelay() async {}
}
