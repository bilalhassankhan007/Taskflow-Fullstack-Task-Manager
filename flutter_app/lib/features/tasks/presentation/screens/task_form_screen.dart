import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_app/features/tasks/data/task_draft_service.dart';
import 'package:flutter_app/features/tasks/domain/task.dart';
import 'package:flutter_app/features/tasks/presentation/providers/task_list_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.availableTasks,
    this.existingTask,
  });

  final List<TaskItem> availableTasks;
  final TaskItem? existingTask;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _draftService = TaskDraftService();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  DateTime? _dueDate;
  TaskStatus _status = TaskStatus.toDo;
  String? _blockedByTaskId;
  bool _isSubmitting = false;

  bool get isEdit => widget.existingTask != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController();
    _descriptionController = TextEditingController();

    if (isEdit) {
      final task = widget.existingTask!;
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _dueDate = task.dueDate;
      _status = task.status;
      _blockedByTaskId = task.blockedByTaskId;
    } else {
      _loadDraft();
      _titleController.addListener(_persistDraft);
      _descriptionController.addListener(_persistDraft);
    }
  }

  Future<void> _loadDraft() async {
    final draft = await _draftService.loadDraft();
    if (draft == null || !mounted) return;

    setState(() {
      _titleController.text = draft['title'] as String? ?? '';
      _descriptionController.text = draft['description'] as String? ?? '';

      final statusString = draft['status'] as String?;
      if (statusString != null) {
        _status = taskStatusFromApi(statusString);
      }

      _blockedByTaskId = draft['blocked_by_task_id'] as String?;
      final dueDateRaw = draft['due_date'] as String?;
      if (dueDateRaw != null && dueDateRaw.isNotEmpty) {
        _dueDate = DateTime.tryParse(dueDateRaw);
      }
    });
  }

  Future<void> _persistDraft() async {
    if (isEdit) return;

    await _draftService.saveDraft({
      'title': _titleController.text,
      'description': _descriptionController.text,
      'due_date': _dueDate?.toIso8601String(),
      'status': taskStatusToApi(_status),
      'blocked_by_task_id': _blockedByTaskId,
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) return;

    setState(() => _dueDate = picked);
    await _persistDraft();
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic> && data['detail'] != null) {
        return data['detail'].toString();
      }
      return error.message ?? 'Request failed';
    }
    return error.toString();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final controller = ref.read(taskListControllerProvider.notifier);

      if (isEdit) {
        await controller.updateTask(
          taskId: widget.existingTask!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          dueDate: _dueDate!,
          status: _status,
          blockedByTaskId: _blockedByTaskId,
        );
      } else {
        await controller.createTask(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          dueDate: _dueDate!,
          status: _status,
          blockedByTaskId: _blockedByTaskId,
        );
        await _draftService.clearDraft();
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_errorMessage(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.removeListener(_persistDraft);
    _descriptionController.removeListener(_persistDraft);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dependencyOptions = widget.availableTasks
        .where((task) => task.id != widget.existingTask?.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Task' : 'Create Task'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Description is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.grey),
              ),
              title: Text(
                _dueDate == null
                    ? 'Select due date'
                    : 'Due date: ${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}',
              ),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TaskStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: TaskStatus.values
                  .map(
                    (status) => DropdownMenuItem<TaskStatus>(
                      value: status,
                      child: Text(taskStatusLabel(status)),
                    ),
                  )
                  .toList(),
              onChanged: (value) async {
                if (value == null) return;
                setState(() => _status = value);
                await _persistDraft();
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              value: _blockedByTaskId,
              decoration: const InputDecoration(labelText: 'Blocked By'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('No dependency'),
                ),
                ...dependencyOptions.map(
                  (task) => DropdownMenuItem<String?>(
                    value: task.id,
                    child: Text(task.title),
                  ),
                ),
              ],
              onChanged: (value) async {
                setState(() => _blockedByTaskId = value);
                await _persistDraft();
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSubmitting ? null : _save,
              child: Text(_isSubmitting ? 'Saving...' : 'Save Task'),
            ),
          ],
        ),
      ),
    );
  }
}
