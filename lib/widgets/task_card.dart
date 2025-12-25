import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskCard({super.key, required this.task, required this.onToggle, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      ),
      confirmDismiss: (_) async { onDelete(); return false; },
      child: GestureDetector(
        onTap: onEdit,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHighest : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: task.isCompleted ? Border.all(color: Colors.green.withOpacity(0.3), width: 2) : null,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: task.isCompleted ? Colors.green : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: task.isCompleted ? Colors.green : cs.onSurface.withOpacity(0.3), width: 2),
                  ),
                  child: task.isCompleted ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: _priorityColor(), shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: cs.primaryContainer.withOpacity(0.5), borderRadius: BorderRadius.circular(6)),
                          child: Text(task.category, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: cs.primary)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(task.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: task.isCompleted ? cs.onSurface.withOpacity(0.5) : cs.onSurface, decoration: task.isCompleted ? TextDecoration.lineThrough : null)),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.5))),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(task.dueDate != null ? Icons.schedule_rounded : Icons.calendar_today_rounded, size: 14, color: _isOverdue() ? Colors.red : cs.onSurface.withOpacity(0.4)),
                        const SizedBox(width: 4),
                        Text(task.dueDate != null ? _fmtDueDate() : 'No due date', style: TextStyle(fontSize: 12, color: _isOverdue() ? Colors.red : cs.onSurface.withOpacity(0.4), fontWeight: _isOverdue() ? FontWeight.w600 : FontWeight.normal)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(onPressed: onEdit, icon: Icon(Icons.edit_rounded, color: cs.onSurface.withOpacity(0.4), size: 20)),
            ],
          ),
        ),
      ),
    );
  }

  Color _priorityColor() {
    switch (task.priority) {
      case 2: return Colors.red;
      case 1: return Colors.orange;
      default: return Colors.green;
    }
  }

  bool _isOverdue() {
    if (task.dueDate == null || task.isCompleted) return false;
    return task.dueDate!.isBefore(DateTime.now());
  }

  String _fmtDueDate() {
    if (task.dueDate == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final due = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
    if (due == today) return 'Today';
    if (due == tomorrow) return 'Tomorrow';
    if (due.isBefore(today)) return 'Overdue';
    final m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${task.dueDate!.day} ${m[task.dueDate!.month - 1]}';
  }
}
