import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';

// TAB 1: TASKS (already working)
//
// This page shows the task list and the form for adding a task.
// The tasks themselves are stored in HomePage, which passes them in
// together with the functions to call when something changes.
class TasksPage extends StatefulWidget {
  final List<Task> tasks;
  final void Function(String title) onAddTask;
  final void Function(int index) onToggleTask;
  final void Function(int index)? onDeleteTask;

  // TODO (Feature 1): Wire onDeleteTask into TaskTile so users can delete tasks.

  const TasksPage({
    super.key,
    required this.tasks,
    required this.onAddTask,
    required this.onToggleTask,
    this.onDeleteTask,
  });

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  // Reads the text typed into the TextField
  final TextEditingController taskController = TextEditingController();

  void submitTask() {
    widget.onAddTask(taskController.text);
    taskController.clear();
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Task input field
          TextField(
            controller: taskController,
            decoration: const InputDecoration(
              hintText: 'Enter a new task',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 10),

          // Add task button
          ElevatedButton(onPressed: submitTask, child: const Text('Add Task')),

          const SizedBox(height: 20),

          const Text(
            'My Academic Tasks',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          // TODO (Feature 2 & 3): Display the total number of tasks and
          // the number of completed tasks here.
          const SizedBox(height: 10),

          // TODO (Feature 4): When the tasks list is empty, show a message
          // such as "No tasks available. Add a new task!" instead of the list.

          // Display tasks
          Expanded(
            child: ListView.builder(
              itemCount: widget.tasks.length,
              itemBuilder: (context, index) {
                return TaskTile(
                  task: widget.tasks[index],
                  onToggle: () => widget.onToggleTask(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
