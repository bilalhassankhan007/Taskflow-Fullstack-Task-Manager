import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app/core/network/dio_client.dart';
import 'package:flutter_app/features/tasks/domain/task.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return TaskRepository(dio);
});

class TaskRepository {
  TaskRepository(this._dio);

  final Dio _dio;

  Future<List<TaskItem>> fetchTasks({
    String? search,
    TaskStatus? status,
  }) async {
    final response = await _dio.get(
      '/api/v1/tasks',
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (status != null) 'status_filter': taskStatusToApi(status),
      },
    );

    final data = response.data as List<dynamic>;
    return data
        .map((item) => TaskItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<TaskItem> createTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    required String? blockedByTaskId,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    final response = await _dio.post(
      '/api/v1/tasks',
      data: {
        'title': title,
        'description': description,
        'due_date': dueDate.toIso8601String().split('T').first,
        'status': taskStatusToApi(status),
        'blocked_by_task_id': blockedByTaskId,
      },
    );

    return TaskItem.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TaskItem> updateTask({
    required String taskId,
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    required String? blockedByTaskId,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    final response = await _dio.put(
      '/api/v1/tasks/$taskId',
      data: {
        'title': title,
        'description': description,
        'due_date': dueDate.toIso8601String().split('T').first,
        'status': taskStatusToApi(status),
        'blocked_by_task_id': blockedByTaskId,
      },
    );

    return TaskItem.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteTask(String taskId) async {
    await _dio.delete('/api/v1/tasks/$taskId');
  }
}
