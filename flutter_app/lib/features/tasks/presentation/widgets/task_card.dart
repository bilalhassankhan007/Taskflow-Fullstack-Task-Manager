import 'package:flutter/material.dart';
import 'package:flutter_app/features/tasks/domain/task.dart';
import 'package:intl/intl.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.searchText,
    required this.onTap,
    required this.onDelete,
  });

  final TaskItem task;
  final String searchText;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.toDo:
        return Colors.blueGrey;
      case TaskStatus.inProgress:
        return Colors.orange;
      case TaskStatus.done:
        return Colors.green;
    }
  }

  TextSpan _buildHighlightedText(String text, String query) {
    if (query.trim().isEmpty) {
      return TextSpan(text: text);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final matchIndex = lowerText.indexOf(lowerQuery);

    if (matchIndex == -1) {
      return TextSpan(text: text);
    }

    final matchEnd = matchIndex + query.length;

    return TextSpan(
      children: [
        TextSpan(text: text.substring(0, matchIndex)),
        TextSpan(
          text: text.substring(matchIndex, matchEnd),
          style: const TextStyle(
            backgroundColor: Colors.yellow,
            fontWeight: FontWeight.w700,
          ),
        ),
        TextSpan(text: text.substring(matchEnd)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final blocked = task.isBlocked;

    return Opacity(
      opacity: blocked ? 0.65 : 1,
      child: Card(
        color: blocked ? Colors.grey.shade200 : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w700,
                                  ),
                          children: [
                            _buildHighlightedText(task.title, searchText)
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(
                      label: Text(taskStatusLabel(task.status)),
                      backgroundColor:
                          _statusColor(task.status).withOpacity(0.14),
                      side: BorderSide(color: _statusColor(task.status)),
                    ),
                    Chip(
                      label:
                          Text(DateFormat('dd MMM yyyy').format(task.dueDate)),
                    ),
                  ],
                ),
                if (task.blockedByTitle != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        blocked
                            ? Icons.lock_outline
                            : Icons.check_circle_outline,
                        size: 18,
                        color: blocked ? Colors.redAccent : Colors.green,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          blocked
                              ? 'Blocked by: ${task.blockedByTitle}'
                              : 'Dependency completed: ${task.blockedByTitle}',
                          style: TextStyle(
                            color: blocked ? Colors.redAccent : Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
