import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

// TAB 2: PROGRESS (starter page - make it your own!)
//
// This page receives the same list of tasks as the Tasks tab,
// so you can use it to calculate statistics.
class ProgressPage extends StatelessWidget {
  final List<Task> tasks;

  const ProgressPage({super.key, required this.tasks});

  // TODO (Feature 3): Write a function that uses a loop and an if statement
  // to count how many tasks are completed, and returns the count as an int.

  @override
  Widget build(BuildContext context) {
    // ListView (not Column) so the page can scroll on small screens
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: const [
        Text(
          'My Progress',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Text(
          'Your task statistics will appear here.',
          textAlign: TextAlign.center,
        ),

        // TODO (Your ideas): Show things like:
        //  - total tasks and completed tasks
        //  - tasks still to do
        //  - a progress bar (look up LinearProgressIndicator)
        //  - a motivational message when all tasks are done
      ],
    );
  }
}
