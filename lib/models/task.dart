/// Represents a single academic task in StudyFlow.
class Task {
  String title;
  bool isCompleted;
  String category;
  String priority;
  DateTime? dueDate;

  Task({
    required this.title,
    this.isCompleted = false,
    this.category = 'General',
    this.priority = 'Medium',
    this.dueDate,
  });
}
