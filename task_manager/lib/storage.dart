// storage.dart
import 'dart:io';
import 'dart:convert';
import 'package:task_manager/exceptions.dart';
import 'task.dart';

class TaskStorage {
  final String filePath;

  TaskStorage(this.filePath);

  Future<void> saveTasksOrThrow(List<Task> tasks) async {
    try {
      final file = File(filePath);
      // เปลี่ยนมาใช้ .toJson() ของ object แทนการ map เอง
      final jsonList = tasks.map((task) => task.toJson()).toList();

      final jsonString = JsonEncoder.withIndent('  ').convert(jsonList);
      await file.writeAsString(jsonString);
      print('Saved ${tasks.length} tasks successfully');
    } on FileSystemException catch (e) {
      throw StorageException('save', e.message);
    } catch (e) {
      throw StorageException('save', e.toString());
    }
  }

  Future<List<Task>> loadTasksOrThrow() async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        return [];
      }

      final jsonString = await file.readAsString();
      final jsonList = jsonDecode(jsonString) as List;

      return jsonList.map((json) {
        try {
          // ใช้ Task.fromJson ซึ่งจะฉลาดพอที่จะสร้าง PriorityTask/RecurringTask ให้เอง
          return Task.fromJson(json as Map<String, dynamic>);
        } catch (e) {
          throw StorageException(
            'load',
            'Invalid task data for ID: ${json['id'] ?? 'unknown'}',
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
}