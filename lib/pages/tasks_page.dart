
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
    final title = taskController.text.trim();

    if (title.isEmpty) return;

    widget.onAddTask(title);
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

    final completedTasks =
        widget.tasks.where((task) => task.isCompleted).length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          TextField(
            controller: taskController,
            decoration: const InputDecoration(
              hintText: 'Enter a new task',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.add_task),
            ),
            onSubmitted: (_) => submitTask(),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: submitTask,
              icon: const Icon(Icons.add),
              label: const Text('Add Task'),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'My Academic Tasks',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const Icon(Icons.list_alt),
                        const SizedBox(height: 5),
                        Text(
                          '$totalTasks',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Total Tasks'),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '$completedTasks',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text('Completed'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Expanded(
            child: totalTasks == 0
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.task_alt,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No tasks available. Add a new task!',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: totalTasks,
                    itemBuilder: (context, index) {
                      return TaskTile(
                        task: widget.tasks[index],
                        onToggle: () => widget.onToggleTask(index),
                        onDelete: () =>
                            widget.onDeleteTask?.call(index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
