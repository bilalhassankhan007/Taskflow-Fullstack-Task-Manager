import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_app/core/utils/debouncer.dart';
import 'package:flutter_app/features/tasks/data/task_repository.dart';
import 'package:flutter_app/features/tasks/domain/task.dart';

final taskListControllerProvider =
    AsyncNotifierProvider<TaskListController, List<TaskItem>>(
  TaskListController.new,
);

class TaskListController extends AsyncNotifier<List<TaskItem>> {
  late final TaskRepository _repository;
  final Debouncer _debouncer =
      Debouncer(delay: const Duration(milliseconds: 300));

  String _search = '';
  TaskStatus? _status;

  @override
  Future<List<TaskItem>> build() async {
    _repository = ref.watch(taskRepositoryProvider);
    ref.onDispose(_debouncer.dispose);
    return _fetch();
  }

  Future<List<TaskItem>> _fetch() {
    return _repository.fetchTasks(
      search: _search,
      status: _status,
    );
  }

  Future<void> refreshTasks() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  void setSearchDebounced(String value) {
    _debouncer.run(() async {
      _search = value;
      await refreshTasks();
    });
  }

  Future<void> setStatus(TaskStatus? value) async {
    _status = value;
    await refreshTasks();
  }

  Future<void> createTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    required String? blockedByTaskId,
  }) async {
    await _repository.createTask(
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedByTaskId: blockedByTaskId,
    );
    await refreshTasks();
  }

  Future<void> updateTask({
    required String taskId,
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    required String? blockedByTaskId,
  }) async {
    await _repository.updateTask(
      taskId: taskId,
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedByTaskId: blockedByTaskId,
    );
    await refreshTasks();
  }

  Future<void> deleteTask(String taskId) async {
    await _repository.deleteTask(taskId);
    await refreshTasks();
  }
}
