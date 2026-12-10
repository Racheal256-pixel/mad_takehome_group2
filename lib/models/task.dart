/// Represents a single academic task in Skooly.
class Task {
  static const List<String> categories = [
    'General',
    'Assignment',
    'Class',
    'Revision',
    'Exam',
  ];

  static const List<String> priorities = [
    'High',
    'Medium',
    'Low',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String title;
  bool isCompleted;
  String category;
  String priority;
  DateTime? dueDate;
  String notes;

  Task({
    required this.title,
    this.isCompleted = false,
    this.category = 'General',
    this.priority = 'Medium',
    this.dueDate,
    this.notes = '',
  });

  /// Short human-readable due date (e.g. "Dec 11"), or null when unset.
  String? get formattedDueDate {
    final date = dueDate;
    if (date == null) return null;
    return '${_months[date.month - 1]} ${date.day}';
  }
}
