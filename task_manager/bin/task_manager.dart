import 'package:task_manager/result.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';

import 'package:task_manager/storage.dart';

// Make main async to use await
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

Future<void> runApp() async {
  final manager = TaskManager();

  print('\n--- Testing Result Pattern ---');

  // Test successful operation
  final result1 = manager.addTaskSafe(Task(id: '1', title: 'Learn Generics'));

  result1.onSuccess((task) {
    print('Successfully added: ${task.title}');
  });

  result1.onFailure((error) {
    print('Failed: $error');
  });

  // Test duplicate task
  final result2 = manager.addTaskSafe(Task(id: '1', title: 'Duplicate'));

  result2
    ..onSuccess((task) => print('Added: $task'))
    ..onFailure((error) => print('Error: $error'));

  // Test chaining with map
  final result3 = manager
      .findTaskSafe('1')
      .map((task) => task.title.toUpperCase());

  print('Uppercase title: ${result3.valueOrNull}');

  // Test value extraction
  final taskOrNull = manager.findTaskSafe('1').valueOrNull;
  print('Found task: $taskOrNull');

  final notFoundTask = manager
      .findTaskSafe('999')
      .valueOr(Task(id: 'default', title: 'Default Task'));
  print('Default task: $notFoundTask');
}
