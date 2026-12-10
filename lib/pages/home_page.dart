import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';
import 'profile_page.dart';
import 'progress_page.dart';
import 'tasks_page.dart';

/// Main shell of Skooly holding shared task state and bottom navigation.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Task> tasks = [
    Task(
      title: 'Complete Dart assignment',
      category: 'Assignment',
      priority: 'High',
      dueDate: DateTime(2026, 12, 11),
      notes: 'Review classes, lists, maps, and submit before 5:00 PM.',
    ),
    Task(
      title: 'Attend programming class',
      category: 'Class',
      priority: 'Medium',
      dueDate: DateTime(2026, 12, 10),
      notes: 'Bring laptop for Flutter widgets lab.',
    ),
    Task(
      title: 'Read Flutter notes',
      isCompleted: true,
      category: 'Revision',
      priority: 'Low',
      notes: 'Focus on StatefulWidget and NavigationBar.',
    ),
  ];

  int selectedTab = 0;

  void addTask(
    String title, {
    String category = 'General',
    String priority = 'Medium',
    DateTime? dueDate,
    String notes = '',
  }) {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) {
      setState(() {
        tasks.add(
          Task(
            title: trimmed,
            category: category,
            priority: priority,
            dueDate: dueDate,
            notes: notes.trim(),
          ),
        );
      });
    }
  }

  void toggleTask(int index) {
    if (index < 0 || index >= tasks.length) return;
    setState(() {
      tasks[index].isCompleted = !tasks[index].isCompleted;
    });
  }

  void deleteTask(int index) {
    if (index < 0 || index >= tasks.length) return;
    setState(() {
      tasks.removeAt(index);
    });
  }

  void updateTask(
    int index, {
    String? title,
    String? category,
    String? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? notes,
  }) {
    if (index < 0 || index >= tasks.length) return;
    setState(() {
      final task = tasks[index];
      if (title != null && title.trim().isNotEmpty) {
        task.title = title.trim();
      }
      if (category != null) task.category = category;
      if (priority != null) task.priority = priority;
      if (clearDueDate) {
        task.dueDate = null;
      } else if (dueDate != null) {
        task.dueDate = dueDate;
      }
      if (notes != null) task.notes = notes.trim();
    });
  }

  int get _pendingCount => tasks.where((task) => !task.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      TasksPage(
        tasks: tasks,
        onAddTask: addTask,
        onToggleTask: toggleTask,
        onDeleteTask: deleteTask,
        onUpdateTask: updateTask,
      ),
      ProgressPage(tasks: tasks),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Skooly',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: pages[selectedTab],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.border),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (int index) {
            setState(() {
              selectedTab = index;
            });
          },
          destinations: [
            NavigationDestination(
              icon: Badge(
                isLabelVisible: _pendingCount > 0,
                label: Text('$_pendingCount'),
                backgroundColor: AppTheme.secondary,
                child: const Icon(Icons.task_alt_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: _pendingCount > 0,
                label: Text('$_pendingCount'),
                backgroundColor: AppTheme.secondary,
                child: const Icon(Icons.task_alt_rounded),
              ),
              label: 'Tasks',
            ),
            const NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Progress',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
