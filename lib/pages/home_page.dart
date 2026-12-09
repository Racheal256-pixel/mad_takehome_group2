import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';
import 'profile_page.dart';
import 'progress_page.dart';
import 'tasks_page.dart';

/// Main shell of StudyFlow holding shared task state and bottom navigation.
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
    ),
    Task(
      title: 'Attend programming class',
      category: 'Class',
      priority: 'Medium',
    ),
    Task(
      title: 'Read Flutter notes',
      isCompleted: true,
      category: 'Revision',
      priority: 'Low',
    ),
  ];

  int selectedTab = 0;

  void addTask(
    String title, {
    String category = 'General',
    String priority = 'Medium',
    DateTime? dueDate,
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

  int get _pendingCount => tasks.where((task) => !task.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      TasksPage(
        tasks: tasks,
        onAddTask: addTask,
        onToggleTask: toggleTask,
        onDeleteTask: deleteTask,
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
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.school_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppTheme.appName),
                Text(
                  AppTheme.appTagline,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                  ),
                ),
              ],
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
