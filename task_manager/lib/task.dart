// task.dart

class Task {
  final String id;
  String title;
  String description;
  DateTime? dueDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.isCompleted = false,
  });

  void complete() {
    isCompleted = true;
  }

  bool isOverdue() {
    final due = dueDate;
    if (due == null) return false;
    return DateTime.now().isAfter(due);
  }

  // --- ส่วนที่เพิ่มใหม่สำหรับ JSON ---

  // แปลง Object เป็น Map (JSON)
  Map<String, dynamic> toJson() {
    return {
      'type': 'Task', // ระบุประเภทงาน
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  // สร้าง Object จาก Map (Factory ที่ฉลาด เลือกประเภทให้เอง)
  factory Task.fromJson(Map<String, dynamic> json) {
    // เช็คประเภทงานก่อนสร้าง
    final type = json['type'];
    if (type == 'PriorityTask') return PriorityTask.fromJson(json);
    if (type == 'RecurringTask') return RecurringTask.fromJson(json);

    // ถ้าเป็น Task ธรรมดา
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  @override
  String toString() {
    final status = isCompleted ? 'Completed' : 'Pending';
    final due = dueDate != null
        ? 'Due: ${dueDate!.toLocal().toString().split(' ')[0]}'
        : 'No due date';
    return 'Task: $title ($status) - $due';
  }
}

class PriorityTask extends Task {
  final int priority;

  PriorityTask({
    required super.id,
    required super.title,
    super.description,
    super.dueDate,
    super.isCompleted,
    this.priority = 2,
  }) : assert(priority >= 1 && priority <= 3, 'Priority must be between 1 and 3');

  String get priorityLabel {
    switch (priority) {
      case 1: return 'High';
      case 2: return 'Medium';
      case 3: return 'Low';
      default: return 'Unknown';
    }
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson(); // เอาข้อมูลพื้นฐานมาก่อน
    json['type'] = 'PriorityTask'; // เปลี่ยนประเภท
    json['priority'] = priority; // เพิ่มข้อมูล priority
    return json;
  }

  factory PriorityTask.fromJson(Map<String, dynamic> json) {
    return PriorityTask(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      isCompleted: json['isCompleted'] ?? false,
      priority: json['priority'] ?? 2,
    );
  }

  @override
  String toString() => '${super.toString()} [Priority: $priorityLabel]';
}

class RecurringTask extends Task {
  final int intervalDays;
  DateTime? lastCompleted;

  RecurringTask({
    required super.id,
    required super.title,
    super.description,
    super.dueDate,
    super.isCompleted,
    required this.intervalDays,
    this.lastCompleted,
  }) : assert(intervalDays > 0, 'Interval must be positive');

  DateTime? getNextDueDate() {
    final last = lastCompleted ?? dueDate;
    if (last == null) return null;
    return last.add(Duration(days: intervalDays));
  }

  @override
  void complete() {
    super.complete();
    lastCompleted = DateTime.now();
    isCompleted = false;
    dueDate = getNextDueDate();
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json['type'] = 'RecurringTask';
    json['intervalDays'] = intervalDays;
    json['lastCompleted'] = lastCompleted?.toIso8601String();
    return json;
  }

  factory RecurringTask.fromJson(Map<String, dynamic> json) {
    return RecurringTask(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      isCompleted: json['isCompleted'] ?? false,
      intervalDays: json['intervalDays'],
      lastCompleted: json['lastCompleted'] != null
          ? DateTime.parse(json['lastCompleted'])
          : null,
    );
  }

  @override
  String toString() => '${super.toString()} [Repeats every $intervalDays days]';
}