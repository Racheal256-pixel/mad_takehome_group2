// A class that describes ONE task.
// Every task has a title (String) and a completion status (bool).
class Task {
  String title;
  bool isCompleted;

  Task({required this.title, this.isCompleted = false});

  // TODO (Optional): Add more information to a task, for example
  // a subject (String), a due date (DateTime) or a priority (int).
}
