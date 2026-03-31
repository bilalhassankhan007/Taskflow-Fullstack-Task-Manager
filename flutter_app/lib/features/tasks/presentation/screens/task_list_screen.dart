import 'package:flutter/material.dart';
import 'package:flutter_app/features/tasks/domain/task.dart';
import 'package:flutter_app/features/tasks/presentation/providers/task_list_controller.dart';
import 'package:flutter_app/features/tasks/presentation/screens/task_form_screen.dart';
import 'package:flutter_app/features/tasks/presentation/widgets/task_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();
  TaskStatus? _selectedStatus;

  Future<void> _openCreate(List<TaskItem> tasks) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(availableTasks: tasks),
      ),
    );
  }

  Future<void> _openEdit(TaskItem task, List<TaskItem> tasks) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          existingTask: task,
          availableTasks: tasks,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(TaskItem task) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Task'),
            content: Text('Delete "${task.title}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;

    if (!shouldDelete) return;

    try {
      await ref.read(taskListControllerProvider.notifier).deleteTask(task.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task deleted')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(taskListControllerProvider.notifier).refreshTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(taskListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by title',
              ),
              onChanged: (value) {
                ref
                    .read(taskListControllerProvider.notifier)
                    .setSearchDebounced(value);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TaskStatus?>(
              value: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Filter by status'),
              items: const [
                DropdownMenuItem<TaskStatus?>(
                  value: null,
                  child: Text('All statuses'),
                ),
                DropdownMenuItem<TaskStatus?>(
                  value: TaskStatus.toDo,
                  child: Text('To-Do'),
                ),
                DropdownMenuItem<TaskStatus?>(
                  value: TaskStatus.inProgress,
                  child: Text('In Progress'),
                ),
                DropdownMenuItem<TaskStatus?>(
                  value: TaskStatus.done,
                  child: Text('Done'),
                ),
              ],
              onChanged: (value) async {
                setState(() => _selectedStatus = value);
                await ref
                    .read(taskListControllerProvider.notifier)
                    .setStatus(value);
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: tasksAsync.when(
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return const Center(
                      child: Text('No tasks found'),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(taskListControllerProvider.notifier)
                        .refreshTasks(),
                    child: ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];

                        return TaskCard(
                          task: task,
                          searchText: _searchController.text,
                          onTap: () => _openEdit(task, tasks),
                          onDelete: () => _confirmDelete(task),
                        );
                      },
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text('Something went wrong\n$error'),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: tasksAsync.when(
        data: (tasks) => FloatingActionButton(
          onPressed: () => _openCreate(tasks),
          child: const Icon(Icons.add),
        ),
        loading: () => null,
        error: (_, __) => null,
      ),
    );
  }
}
