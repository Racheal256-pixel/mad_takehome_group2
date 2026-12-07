import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

// A reusable widget that shows ONE task as a card.
class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;

  // TODO (Feature 1): Add an onDelete function here, like onToggle.

  const TaskTile({super.key, required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (value) {
            onToggle();
          },
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),
        // TODO (Feature 1): Add a delete IconButton here using the
        // "trailing" property of ListTile, and call onDelete when pressed.
      ),
    );
  }
}
