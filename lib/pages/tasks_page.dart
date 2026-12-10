import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../widgets/task_tile.dart';

class TasksPage extends StatefulWidget {
  final List<Task> tasks;
  final void Function(String title) onAddTask;
  final void Function(int index) onToggleTask;
  final void Function(int index)? onDeleteTask;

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
    final totalTasks = widget.tasks.length;
    final completedTasks = widget.tasks
        .where((task) => task.isCompleted)
        .length;
    final pendingTasks = totalTasks - completedTasks;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: taskController,
            decoration: const InputDecoration(
              hintText: 'Enter a new task',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 10),

          ElevatedButton(onPressed: submitTask, child: const Text('Add Task')),

          const SizedBox(height: 20),

          const Text(
            'My Academic Tasks',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 12),

          // Task counters
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              Chip(label: Text('Total: $totalTasks')),
              Chip(label: Text('Completed: $completedTasks')),
              Chip(label: Text('Pending: $pendingTasks')),
            ],
          ),

          const SizedBox(height: 12),

          // Empty state or task list
          Expanded(
            child: widget.tasks.isEmpty
                ? const Center(
                    child: Text(
                      'No tasks available. Add a new task!',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: widget.tasks.length,
                    itemBuilder: (context, index) {
                      return TaskTile(
                        task: widget.tasks[index],
                        onToggle: () => widget.onToggleTask(index),
                        onDelete: widget.onDeleteTask == null
                            ? null
                            : () => widget.onDeleteTask!(index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
