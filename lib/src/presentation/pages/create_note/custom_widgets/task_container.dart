import 'package:flutter/material.dart';
import 'package:memomap/src/domain/entities/task.dart';
import 'package:memomap/src/domain/entities/note.dart';

class TaskContainer extends StatefulWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final List<Task> tasks;
  final Note? note;
  final Task task;
  final Function(String) onTextChanged;

  const TaskContainer({
    super.key,
    required this.task,
    required this.onTextChanged,
    required this.titleController,
    required this.descriptionController,
    required this.tasks,
    this.note,
  });

  @override
  _TaskContainerState createState() => _TaskContainerState();
}

class _TaskContainerState extends State<TaskContainer> {
  late TextEditingController _textEditingController;

  @override
  void initState() {
    super.initState();
    _textEditingController = TextEditingController(text: widget.task.text);
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1B2838) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? const Color(0xFF2D3F50) : Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Transform.scale(
            scale: 1.1,
            child: Checkbox(
              value: widget.task.isCompleted,
              onChanged: (value) {
                setState(() {
                  widget.task.isCompleted = value ?? false;
                });
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              activeColor: const Color(0xFF156FEE),
              side: BorderSide(
                color: isDarkMode ? Colors.grey[500]! : Colors.grey[400]!,
                width: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: widget.onTextChanged,
              enabled: true, // Always enabled
              decoration: InputDecoration(
                hintText: 'Add a task...',
                hintStyle: TextStyle(
                  color: isDarkMode ? Colors.grey[500] : Colors.grey[400],
                  fontSize: 15,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              controller: _textEditingController,
              style: TextStyle(
                color: widget.task.isCompleted
                    ? (isDarkMode ? Colors.grey[500] : Colors.grey[400])
                    : (isDarkMode ? Colors.grey[300] : Colors.grey[800]),
                fontSize: 15,
                decoration:
                    widget.task.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }
}
