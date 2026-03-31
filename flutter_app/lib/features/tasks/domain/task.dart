enum TaskStatus { toDo, inProgress, done }

TaskStatus taskStatusFromApi(String value) {
  switch (value) {
    case 'TO_DO':
      return TaskStatus.toDo;
    case 'IN_PROGRESS':
      return TaskStatus.inProgress;
    case 'DONE':
      return TaskStatus.done;
    default:
      return TaskStatus.toDo;
  }
}

String taskStatusToApi(TaskStatus value) {
  switch (value) {
    case TaskStatus.toDo:
      return 'TO_DO';
    case TaskStatus.inProgress:
      return 'IN_PROGRESS';
    case TaskStatus.done:
      return 'DONE';
  }
}

String taskStatusLabel(TaskStatus value) {
  switch (value) {
    case TaskStatus.toDo:
      return 'To-Do';
    case TaskStatus.inProgress:
      return 'In Progress';
    case TaskStatus.done:
      return 'Done';
  }
}

class TaskItem {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final String? blockedByTaskId;
  final String? blockedByTitle;
  final bool isBlocked;

  const TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    required this.blockedByTaskId,
    required this.blockedByTitle,
    required this.isBlocked,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json['id'].toString(),
      title: json['title'] as String,
      description: json['description'] as String,
      dueDate: DateTime.parse(json['due_date'] as String),
      status: taskStatusFromApi(json['status'] as String),
      blockedByTaskId: json['blocked_by_task_id']?.toString(),
      blockedByTitle: json['blocked_by_title']?.toString(),
      isBlocked: json['is_blocked'] as bool? ?? false,
    );
  }
}
