import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:task_manager/storage.dart';

void main(List<String> arguments) async {
  print('Welcome to Task Manager CLI (Improved)!');
  await runApp();
}

Future<void> runApp() async {
  // 1. Setup: สร้าง Manager และ Storage
  final storage = TaskStorage('tasks.json');
  final manager = TaskManager();

  // --- 5. Load Tasks from JSON (โหลดข้อมูลเก่าถ้ามี) ---
  print('\n--- Loading Tasks ---');
  try {
    final loadedTasks = await storage.loadTasksOrThrow();
    if (loadedTasks.isNotEmpty) {
      // ต้องเพิ่มเมธอด loadTasks ใน TaskManager (ตามที่แนะนำไปรอบก่อน)
      // หรือวนลูป add ทีละตัวก็ได้ครับ
      for (var task in loadedTasks) {
        try {
          manager.addTask(task);
        } catch (_) {
          // ข้ามงานที่ ID ซ้ำ (ถ้ามี)
        }
      }
      print('Loaded ${loadedTasks.length} tasks from file.');
    } else {
      print('No saved tasks found.');
    }
  } catch (e) {
    print('Error loading tasks: $e');
  }

  // --- 1. Add Tasks (เพิ่มงานใหม่) ---
  print('\n--- 1. Adding New Tasks ---');
  try {
    // เพิ่มงานทั่วไป
    manager.addTask(Task(id: '1', title: 'Buy Groceries', description: 'Milk, Bread, Eggs'));
    print('Added: Task 1');

    // เพิ่มงานด่วน (Priority)
    manager.addTask(PriorityTask(id: '2', title: 'Finish Dart Project', priority: 1));
    print('Added: Task 2 (Priority)');

    // เพิ่มงานที่ทำซ้ำ (Recurring)
    manager.addTask(RecurringTask(id: '3', title: 'Water Plants', intervalDays: 7));
    print('Added: Task 3 (Recurring)');
    
  } catch (e) {
    print('Failed to add task: $e');
  }

  // --- 2. Edit Task (แก้ไขงาน) ---
  print('\n--- 2. Editing Task (ID: 1) ---');
  try {
    // แก้ไข Title และทำเครื่องหมายว่าเสร็จ
    manager.editTask('1', title: 'Buy Groceries & Fruit', isCompleted: true);
    print('Task 1 updated successfully.');
    
    // ลองปริ้นดูผลลัพธ์
    final task1 = manager.allTasks.firstWhere((t) => t.id == '1');
    print('Current state: $task1');
  } catch (e) {
    print('Failed to edit task: $e');
  }

  // --- 3. Search Task (ค้นหางาน) ---
  print('\n--- 3. Searching for "Project" ---');
  final searchResults = manager.searchTasks('Project');
  if (searchResults.isEmpty) {
    print('No tasks found.');
  } else {
    for (var task in searchResults) {
      print('Found: $task');
    }
  }

  // --- 4. Delete Task (ลบงาน) ---
  print('\n--- 4. Deleting Task (ID: 3) ---');
  try {
    manager.removeTask('3');
    print('Task 3 removed successfully.');
  } catch (e) {
    print('Failed to remove task: $e');
  }

  // แสดงงานที่เหลือทั้งหมด
  print('\n--- Current All Tasks ---');
  for (var task in manager.allTasks) {
    print(task);
  }

  // --- 5. Save Tasks to JSON (บันทึกข้อมูล) ---
  print('\n--- 5. Saving Tasks to File ---');
  try {
    await storage.saveTasksOrThrow(manager.allTasks);
    // saveTasksOrThrow จะปริ้นข้อความ "Saved..." ให้อยู่แล้วใน class Storage
  } catch (e) {
    print('Failed to save tasks: $e');
  }
  
  print('\nExiting program...');
}