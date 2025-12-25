import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task;
  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _taskService = TaskService();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  int _priority = 1;
  String _category = 'Personal';
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  bool get isEditing => widget.task != null;

  final _categories = ['Personal', 'Work', 'Study', 'Health', 'Shopping', 'Other'];
  final _priorities = [
    {'label': 'Low', 'value': 0, 'color': Colors.green},
    {'label': 'Medium', 'value': 1, 'color': Colors.orange},
    {'label': 'High', 'value': 2, 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(text: widget.task?.description ?? '');
    if (isEditing) {
      _priority = widget.task!.priority;
      _category = widget.task!.category;
      _dueDate = widget.task!.dueDate;
      if (_dueDate != null) _dueTime = TimeOfDay.fromDateTime(_dueDate!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? cs.surface : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: isDark ? cs.surfaceContainerHighest : Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.arrow_back_rounded, color: cs.onSurface),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(isEditing ? 'Edit Task' : 'New Task', style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Title'),
              const SizedBox(height: 8),
              _textField(_titleController, 'Enter task title', validator: (v) => v == null || v.isEmpty ? 'Please enter a title' : null),
              const SizedBox(height: 20),
              _label('Description'),
              const SizedBox(height: 8),
              _textField(_descriptionController, 'Enter description (optional)', maxLines: 4),
              const SizedBox(height: 20),
              _label('Category'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _categories.map((cat) {
                  final sel = _category == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _category = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: sel ? cs.primary : (isDark ? cs.surfaceContainerHighest : Colors.white),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_catIcon(cat), size: 18, color: sel ? Colors.white : cs.onSurface.withOpacity(0.6)),
                          const SizedBox(width: 6),
                          Text(cat, style: TextStyle(color: sel ? Colors.white : cs.onSurface, fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              _label('Priority'),
              const SizedBox(height: 12),
              Row(
                children: _priorities.map((p) {
                  final sel = _priority == p['value'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _priority = p['value'] as int),
                      child: Container(
                        margin: EdgeInsets.only(right: (p['value'] as int) < 2 ? 10 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: sel ? p['color'] as Color : (isDark ? cs.surfaceContainerHighest : Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: sel ? p['color'] as Color : Colors.transparent, width: 2),
                        ),
                        child: Center(child: Text(p['label'] as String, style: TextStyle(color: sel ? Colors.white : cs.onSurface, fontWeight: FontWeight.w600))),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              _label('Due Date & Time'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: isDark ? cs.surfaceContainerHighest : Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, color: cs.primary, size: 20),
                            const SizedBox(width: 12),
                            Text(_dueDate != null ? _fmtDate(_dueDate!) : 'Select Date', style: TextStyle(color: _dueDate != null ? cs.onSurface : cs.onSurface.withOpacity(0.5))),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectTime,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: isDark ? cs.surfaceContainerHighest : Colors.white, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            Icon(Icons.access_time_rounded, color: cs.primary, size: 20),
                            const SizedBox(width: 12),
                            Text(_dueTime != null ? _dueTime!.format(context) : 'Select Time', style: TextStyle(color: _dueTime != null ? cs.onSurface : cs.onSurface.withOpacity(0.5))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_dueDate != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(() { _dueDate = null; _dueTime = null; }),
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    label: const Text('Clear date'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ),
              ],
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _saveTask,
                  style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: Text(isEditing ? 'Update Task' : 'Create Task', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface));

  Widget _textField(TextEditingController c, String hint, {int maxLines = 1, String? Function(String?)? validator}) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: c,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: isDark ? cs.surfaceContainerHighest : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: cs.primary, width: 2)),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }

  IconData _catIcon(String c) {
    switch (c) {
      case 'Personal': return Icons.person_rounded;
      case 'Work': return Icons.work_rounded;
      case 'Study': return Icons.school_rounded;
      case 'Health': return Icons.favorite_rounded;
      case 'Shopping': return Icons.shopping_cart_rounded;
      default: return Icons.folder_rounded;
    }
  }

  Future<void> _selectDate() async {
    final p = await showDatePicker(context: context, initialDate: _dueDate ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365 * 5)));
    if (p != null) setState(() => _dueDate = p);
  }

  Future<void> _selectTime() async {
    final p = await showTimePicker(context: context, initialTime: _dueTime ?? TimeOfDay.now());
    if (p != null) setState(() => _dueTime = p);
  }

  String _fmtDate(DateTime d) {
    final m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      DateTime? fd;
      if (_dueDate != null) fd = DateTime(_dueDate!.year, _dueDate!.month, _dueDate!.day, _dueTime?.hour ?? 23, _dueTime?.minute ?? 59);
      final task = Task(
        id: isEditing ? widget.task!.id : const Uuid().v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        createdAt: isEditing ? widget.task!.createdAt : DateTime.now(),
        dueDate: fd,
        isCompleted: isEditing ? widget.task!.isCompleted : false,
        priority: _priority,
        category: _category,
      );
      if (isEditing) { _taskService.updateTask(task); } else { _taskService.addTask(task); }
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEditing ? 'Task updated' : 'Task created'), behavior: SnackBarBehavior.floating));
    }
  }
}
