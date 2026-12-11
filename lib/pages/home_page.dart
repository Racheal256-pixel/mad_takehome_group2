import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';
import 'profile_page.dart';
import 'progress_page.dart';
import 'tasks_page.dart';

/// Main shell of Skooly — shared task state, bottom nav, transitions, notifications.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  // ── Task state ─────────────────────────────────────────────────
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

  // ── Tab & animation state ──────────────────────────────────────
  int _selectedTab = 0;
  int _previousTab = 0;
  late final AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _buildAnimations(forward: true);
    _animController.forward();
  }

  void _buildAnimations({required bool forward}) {
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    // Slide right when going forward (higher index), left when going back
    final begin = forward ? const Offset(0.06, 0) : const Offset(-0.06, 0);
    _slideAnim = Tween<Offset>(begin: begin, end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
  }

  void _switchTab(int index) {
    if (index == _selectedTab) return;
    final forward = index > _previousTab;
    setState(() {
      _previousTab = _selectedTab;
      _selectedTab = index;
    });
    _buildAnimations(forward: forward);
    _animController.forward(from: 0);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ── Task actions ───────────────────────────────────────────────
  void addTask(String title, {
    String category = 'General',
    String priority = 'Medium',
    DateTime? dueDate,
    String notes = '',
  }) {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) {
      setState(() {
        tasks.add(Task(
          title: trimmed,
          category: category,
          priority: priority,
          dueDate: dueDate,
          notes: notes.trim(),
        ));
      });
    }
  }

  void toggleTask(int index) {
    if (index < 0 || index >= tasks.length) return;
    setState(() => tasks[index].isCompleted = !tasks[index].isCompleted);
  }

  void deleteTask(int index) {
    if (index < 0 || index >= tasks.length) return;
    setState(() => tasks.removeAt(index));
  }

  void updateTask(int index, {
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
      if (title != null && title.trim().isNotEmpty) task.title = title.trim();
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

  int get _pendingCount => tasks.where((t) => !t.isCompleted).length;

  // ── Notifications ──────────────────────────────────────────────
  List<_AppNotification> get _notifications {
    final now = DateTime.now();
    final notes = <_AppNotification>[];

    for (final task in tasks) {
      if (!task.isCompleted &&
          task.dueDate != null &&
          task.dueDate!.isBefore(now)) {
        notes.add(_AppNotification(
          icon: Icons.warning_amber_rounded,
          color: AppTheme.primary,
          title: 'Overdue',
          body: '"${task.title}" was due ${task.formattedDueDate}.',
        ));
      }
    }

    for (final task in tasks) {
      if (!task.isCompleted && task.dueDate != null) {
        final d = task.dueDate!;
        if (d.year == now.year && d.month == now.month && d.day == now.day) {
          notes.add(_AppNotification(
            icon: Icons.today_rounded,
            color: AppTheme.primaryDark,
            title: 'Due today',
            body: '"${task.title}" is due today.',
          ));
        }
      }
    }

    final highPending =
        tasks.where((t) => !t.isCompleted && t.priority == 'High').length;
    if (highPending > 0) {
      notes.add(_AppNotification(
        icon: Icons.flag_rounded,
        color: AppTheme.primary,
        title: 'High priority',
        body:
            '$highPending high-priority task${highPending > 1 ? 's' : ''} still pending.',
      ));
    }

    if (_pendingCount > 0) {
      notes.add(_AppNotification(
        icon: Icons.checklist_rounded,
        color: AppTheme.primaryDark,
        title: 'Pending tasks',
        body:
            'You have $_pendingCount task${_pendingCount > 1 ? 's' : ''} left to complete.',
      ));
    }

    if (notes.isEmpty) {
      notes.add(const _AppNotification(
        icon: Icons.check_circle_rounded,
        color: AppTheme.primary,
        title: 'All caught up!',
        body: 'No pending tasks. Great work!',
      ));
    }

    return notes;
  }

  void _showNotifications() {
    final items = _notifications;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications_rounded,
                    color: AppTheme.primary, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Notifications',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ],
            ),
            const Divider(color: AppTheme.border),
            const SizedBox(height: 8),
            for (final n in items) ...[
              _NotificationRow(notification: n),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final pages = [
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

    final alertCount = _notifications
        .where((n) =>
            n.title == 'Overdue' ||
            n.title == 'Due today' ||
            n.title == 'High priority')
        .length;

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
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            const Text(
              AppTheme.appName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  tooltip: 'Notifications',
                  icon: const Icon(Icons.notifications_outlined,
                      color: Colors.white),
                  onPressed: _showNotifications,
                ),
                if (alertCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: AppTheme.primaryDark, width: 1.5),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$alertCount',
                          style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),

      // ── Left sidebar + page body ─────────────────────────────
      body: SafeArea(
        child: Row(
          children: [
            // Glass effect sidebar navigation
            Container(
              width: 100,
              margin: const EdgeInsets.fromLTRB(8, 8, 0, 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(4, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.9),
                          Colors.white.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        // Logo indicator
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.check_rounded,
                              color: Colors.white, size: 22),
                        ),
                        const SizedBox(height: 20),
                        _NavItem(
                          icon: Icons.task_alt_outlined,
                          selectedIcon: Icons.task_alt_rounded,
                          label: 'Tasks',
                          selected: _selectedTab == 0,
                          badge: _pendingCount > 0 ? '$_pendingCount' : null,
                          onTap: () => _switchTab(0),
                          vertical: true,
                        ),
                        const SizedBox(height: 6),
                        _NavItem(
                          icon: Icons.insights_outlined,
                          selectedIcon: Icons.insights_rounded,
                          label: 'Progress',
                          selected: _selectedTab == 1,
                          onTap: () => _switchTab(1),
                          vertical: true,
                        ),
                        const SizedBox(height: 6),
                        _NavItem(
                          icon: Icons.person_outline_rounded,
                          selectedIcon: Icons.person_rounded,
                          label: 'Profile',
                          selected: _selectedTab == 2,
                          onTap: () => _switchTab(2),
                          vertical: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // White vertical divider line
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: Colors.white,
              indent: 16,
              endIndent: 16,
            ),
            
            // Main content area
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: pages[_selectedTab],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Notification data ──────────────────────────────────────────

class _AppNotification {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _AppNotification({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });
}

class _NotificationRow extends StatelessWidget {
  final _AppNotification notification;
  const _NotificationRow({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: notification.color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: notification.color.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: notification.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(notification.icon,
                size: 16, color: notification.color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notification.title,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: notification.color)),
                const SizedBox(height: 2),
                Text(notification.body,
                    style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                        height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Left-aligned nav item ──────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;
  final bool vertical;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: vertical
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 16)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          selected ? selectedIcon : icon,
                          key: ValueKey(selected),
                          color: selected
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          size: 24,
                        ),
                      ),
                      if (badge != null)
                        Positioned(
                          top: -4,
                          right: -8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.secondary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              badge!,
                              style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppTheme.primary
                          : AppTheme.textSecondary,
                    ),
                    child: Text(label, textAlign: TextAlign.center),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          selected ? selectedIcon : icon,
                          key: ValueKey(selected),
                          color: selected
                              ? AppTheme.primary
                              : AppTheme.textSecondary,
                          size: 24,
                        ),
                      ),
                      if (badge != null)
                        Positioned(
                          top: -4,
                          right: -8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.secondary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              badge!,
                              style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppTheme.primary
                          : AppTheme.textSecondary,
                    ),
                    child: Text(label),
                  ),
                ],
              ),
      ),
    );
  }
}
