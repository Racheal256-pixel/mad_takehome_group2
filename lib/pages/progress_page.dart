import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';

/// Classic, minimalist student progress dashboard in Black, Red, and White.
class ProgressPage extends StatelessWidget {
  final List<Task> tasks;

  const ProgressPage({
    super.key,
    required this.tasks,
  });

  /// Counts completed tasks using a loop and an if statement.
  int countCompletedTasks() {
    int completed = 0;
    for (final task in tasks) {
      if (task.isCompleted) {
        completed++;
      }
    }
    return completed;
  }

  ({String title, String message}) _encouragingFeedback({
    required int totalTasks,
    required int completedTasks,
    required double progress,
  }) {
    if (totalTasks == 0) {
      return (
        title: 'Ready to get started?',
        message: 'Add your first task and begin your productivity journey.',
      );
    }
    if (completedTasks == totalTasks) {
      return (
        title: 'All tasks completed',
        message: 'You have finished every task on your list. Well done.',
      );
    }
    if (progress >= 0.75) {
      return (
        title: 'Almost there',
        message: 'Strong momentum. Only a few tasks left to finish.',
      );
    }
    if (progress >= 0.40) {
      return (
        title: 'Steady progress',
        message: 'You are making consistent progress. Keep going.',
      );
    }
    return (
      title: 'Every step counts',
      message: 'Stay focused and work through your tasks one by one.',
    );
  }

  List<({String label, int completed, int total, Color color})>
      _priorityBreakdown() {
    const orderedPriorities = ['High', 'Medium', 'Low'];
    final seen = <String>{...orderedPriorities};
    final labels = <String>[
      ...orderedPriorities,
      for (final task in tasks)
        if (seen.add(task.priority)) task.priority,
    ];

    return [
      for (final priority in labels)
        if (tasks.any((t) => t.priority == priority) ||
            orderedPriorities.contains(priority))
          (
            label: priority,
            completed: tasks
                .where((t) => t.priority == priority && t.isCompleted)
                .length,
            total: tasks.where((t) => t.priority == priority).length,
            color: _priorityColor(priority),
          ),
    ];
  }

  List<({String label, int completed, int total, Color color})>
      _categoryBreakdown() {
    final categories = <String>[];
    for (final task in tasks) {
      if (!categories.contains(task.category)) {
        categories.add(task.category);
      }
    }

    return [
      for (final category in categories)
        (
          label: category,
          completed: tasks
              .where((t) => t.category == category && t.isCompleted)
              .length,
          total: tasks.where((t) => t.category == category).length,
          color: AppTheme.primaryDark,
        ),
    ];
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return AppTheme.primary;
      case 'medium':
        return AppTheme.primaryDark;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int totalTasks = tasks.length;
    final int completedTasks = countCompletedTasks();
    final int pendingTasks = totalTasks - completedTasks;
    final double progress =
        totalTasks == 0 ? 0.0 : completedTasks / totalTasks;
    final int percentage = (progress * 100).round();

    final feedback = _encouragingFeedback(
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      progress: progress,
    );
    final pendingList = tasks.where((t) => !t.isCompleted).toList();
    final completedList = tasks.where((t) => t.isCompleted).toList();

    return ColoredBox(
      color: AppTheme.scaffoldBackground,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
            children: [
              _buildHeaderCard(context, progress, percentage),
              const SizedBox(height: 22),
              const _SectionLabel(title: 'Task Overview'),
              const SizedBox(height: 10),
              _buildStatGrid(
                totalTasks: totalTasks,
                completedTasks: completedTasks,
                pendingTasks: pendingTasks,
              ),
              const SizedBox(height: 14),
              _buildCompletionCard(
                progress: progress,
                percentage: percentage,
                completedTasks: completedTasks,
                totalTasks: totalTasks,
                pendingTasks: pendingTasks,
              ),
              const SizedBox(height: 14),
              _buildEncouragementCard(feedback),
              const SizedBox(height: 22),
              // Weekly Activity Bar Chart
              const _SectionLabel(title: 'Weekly Activity'),
              const SizedBox(height: 10),
              _buildWeeklyBarChart(tasks),
              const SizedBox(height: 22),
              // Priority Distribution Bar Chart
              const _SectionLabel(title: 'Priority Distribution'),
              const SizedBox(height: 10),
              _buildPriorityBarChart(tasks),
              const SizedBox(height: 22),
              const _SectionLabel(title: 'Breakdown'),
              const SizedBox(height: 10),
              _buildBreakdowns(),
              const SizedBox(height: 22),
              const _SectionLabel(title: 'Task Focus'),
              const SizedBox(height: 10),
              _buildTaskStatusSection(
                pendingList: pendingList,
                completedList: completedList,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build weekly activity bar chart
  Widget _buildWeeklyBarChart(List<Task> tasks) {
    final now = DateTime.now();
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    // Generate simulated weekly data based on task completion
    final weeklyData = <int, int>{};
    for (int i = 0; i < 7; i++) {
      // Simulate data - in real app, you'd track actual completion dates
      weeklyData[i] = (tasks.where((t) => t.isCompleted).length / 7 * (i + 1) / 7).round();
    }
    
    final maxVal = weeklyData.values.fold(0, (a, b) => a > b ? a : b);
    final displayMax = maxVal < 5 ? 5 : maxVal;

    return _ClassicCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tasks Completed This Week',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total: ${tasks.where((t) => t.isCompleted).length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Bar Chart
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final value = weeklyData[index] ?? 0;
                final barHeight = (value / displayMax) * 100;
                final isToday = index == (now.weekday - 1);
                
                return Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Value label
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isToday ? AppTheme.primary : AppTheme.textSecondary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$value',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isToday ? Colors.white : Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Bar
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOut,
                        width: 28,
                        height: barHeight.clamp(8.0, 100.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: isToday
                                ? [AppTheme.primary, AppTheme.secondary]
                                : [const Color(0xFF374151), const Color(0xFF6B7280)],
                          ),
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: isToday
                              ? [
                                  BoxShadow(
                                    color: AppTheme.primary.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Day label
                      Text(
                        weekDays[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isToday ? AppTheme.primary : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  /// Build priority distribution bar chart
  Widget _buildPriorityBarChart(List<Task> tasks) {
    final priorities = ['High', 'Medium', 'Low'];
    final colors = [AppTheme.primary, const Color(0xFF2563EB), const Color(0xFF6B7280)];
    
    final priorityCounts = <String, int>{};
    for (final p in priorities) {
      priorityCounts[p] = tasks.where((t) => t.priority == p).length;
    }
    
    final maxCount = priorityCounts.values.fold(0, (a, b) => a > b ? a : b);
    final displayMax = maxCount < 5 ? 5 : maxCount;

    return _ClassicCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tasks by Priority Level',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          // Horizontal Bar Chart
          Column(
            children: List.generate(priorities.length, (index) {
              final priority = priorities[index];
              final count = priorityCounts[priority] ?? 0;
              final completed = tasks.where((t) => t.priority == priority && t.isCompleted).length;
              final barWidth = (count / displayMax) * 200;
              final completedWidth = (completed / displayMax) * 200;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    // Label
                    SizedBox(
                      width: 60,
                      child: Text(
                        priority,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colors[index],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Bar container
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              // Background bar
                              Container(
                                height: 24,
                                decoration: BoxDecoration(
                                  color: colors[index].withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              // Total bar
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOut,
                                width: barWidth.clamp(0.0, 200.0),
                                height: 24,
                                decoration: BoxDecoration(
                                  color: colors[index].withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              // Completed bar
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOut,
                                width: completedWidth.clamp(0.0, 200.0),
                                height: 24,
                                decoration: BoxDecoration(
                                  color: colors[index],
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '$completed completed',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: colors[index],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '$count total',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    double progress,
    int percentage,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Progress',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Track your productivity and achievements.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFFD4D4D8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 5.5,
                    backgroundColor: const Color(0xFF27272A),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.primary,
                    ),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid({
    required int totalTasks,
    required int completedTasks,
    required int pendingTasks,
  }) {
    final items = [
      (
        title: 'Total Tasks',
        count: totalTasks,
        icon: Icons.assignment_outlined,
        accent: AppTheme.primaryDark,
      ),
      (
        title: 'Completed',
        count: completedTasks,
        icon: Icons.check_circle_outline_rounded,
        accent: AppTheme.primary,
      ),
      (
        title: 'Pending',
        count: pendingTasks,
        icon: Icons.schedule_rounded,
        accent: AppTheme.textSecondary,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 320) {
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in items)
                SizedBox(
                  width: (constraints.maxWidth - 10) / 2,
                  child: _statCard(
                    title: item.title,
                    count: item.count,
                    icon: item.icon,
                    accent: item.accent,
                  ),
                ),
            ],
          );
        }

        return Row(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  title: items[i].title,
                  count: items[i].count,
                  icon: items[i].icon,
                  accent: items[i].accent,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _statCard({
    required String title,
    required int count,
    required IconData icon,
    required Color accent,
  }) {
    return _ClassicCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: accent),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: accent,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard({
    required double progress,
    required int percentage,
    required int completedTasks,
    required int totalTasks,
    required int pendingTasks,
  }) {
    const milestones = [25, 50, 75, 100];

    return _ClassicCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Overall Completion',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Text(
                '$percentage%',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                '$completedTasks of $totalTasks tasks completed',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '$pendingTasks remaining',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppTheme.border),
          ),
          Row(
            children: [
              for (int i = 0; i < milestones.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _MilestoneChip(
                    label: '${milestones[i]}%',
                    reached: totalTasks > 0 && percentage >= milestones[i],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEncouragementCard(
    ({String title, String message}) feedback,
  ) {
    return _ClassicCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            feedback.title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            feedback.message,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdowns() {
    final priorityCard = _BreakdownCard(
      title: 'By Priority',
      entries: _priorityBreakdown(),
      emptyText: 'No tasks to group by priority.',
    );

    final categoryCard = _BreakdownCard(
      title: 'By Category',
      entries: _categoryBreakdown(),
      emptyText: 'No categories yet.',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 520) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: priorityCard),
              const SizedBox(width: 12),
              Expanded(child: categoryCard),
            ],
          );
        }

        return Column(
          children: [
            priorityCard,
            const SizedBox(height: 12),
            categoryCard,
          ],
        );
      },
    );
  }

  Widget _buildTaskStatusSection({
    required List<Task> pendingList,
    required List<Task> completedList,
  }) {
    return _ClassicCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTaskGroupHeader(
            title: 'Up Next (Pending)',
            count: pendingList.length,
            accent: AppTheme.primaryDark,
          ),
          const SizedBox(height: 10),
          if (pendingList.isEmpty)
            const _EmptyGroupNote(
              message: 'No pending tasks. You are all caught up.',
            )
          else
            for (final task in pendingList)
              _TaskStatusRow(
                task: task,
                priorityColor: _priorityColor(task.priority),
              ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppTheme.border),
          ),
          _buildTaskGroupHeader(
            title: 'Completed Tasks',
            count: completedList.length,
            accent: AppTheme.primary,
          ),
          const SizedBox(height: 10),
          if (completedList.isEmpty)
            const _EmptyGroupNote(
              message: 'Completed tasks will appear here.',
            )
          else
            for (final task in completedList)
              _TaskStatusRow(
                task: task,
                priorityColor: _priorityColor(task.priority),
              ),
        ],
      ),
    );
  }

  Widget _buildTaskGroupHeader({
    required String title,
    required int count,
    required Color accent,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: accent,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

class _MilestoneChip extends StatelessWidget {
  final String label;
  final bool reached;

  const _MilestoneChip({
    required this.label,
    required this.reached,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: reached ? AppTheme.primary : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: reached ? AppTheme.primary : AppTheme.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: reached ? Colors.white : AppTheme.textSecondary,
        ),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final String title;
  final List<({String label, int completed, int total, Color color})> entries;
  final String emptyText;

  const _BreakdownCard({
    required this.title,
    required this.entries,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return _ClassicCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            Text(
              emptyText,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            )
          else
            for (int i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _BreakdownBarRow(entry: entries[i]),
            ],
        ],
      ),
    );
  }
}

class _BreakdownBarRow extends StatelessWidget {
  final ({String label, int completed, int total, Color color}) entry;

  const _BreakdownBarRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final ratio = entry.total == 0 ? 0.0 : entry.completed / entry.total;
    final pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: entry.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  entry.label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  '${entry.completed}/${entry.total}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: entry.color,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: entry.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: entry.color,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            // Background track
            Container(
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            // Filled bar
            FractionallySizedBox(
              widthFactor: ratio,
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: entry.color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TaskStatusRow extends StatefulWidget {
  final Task task;
  final Color priorityColor;

  const _TaskStatusRow({
    required this.task,
    required this.priorityColor,
  });

  @override
  State<_TaskStatusRow> createState() => _TaskStatusRowState();
}

class _TaskStatusRowState extends State<_TaskStatusRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final priorityColor = widget.priorityColor;
    final dueLabel = task.formattedDueDate;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _isHovered
              ? const Color(0xFFF8FAFC)
              : (task.isCompleted
                  ? const Color(0xFFFEF2F2)
                  : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _isHovered
                ? AppTheme.primary.withValues(alpha: 0.45)
                : (task.isCompleted
                    ? const Color(0xFFFECACA)
                    : AppTheme.border),
          ),
        ),
        child: Row(
          children: [
            Icon(
              task.isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
              color: task.isCompleted
                  ? AppTheme.primary
                  : AppTheme.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _MiniTag(
                        label: task.priority,
                        color: priorityColor,
                      ),
                      _MiniTag(
                        label: task.category,
                        color: AppTheme.textSecondary,
                      ),
                      if (dueLabel != null)
                        _MiniTag(
                          label: dueLabel,
                          color: AppTheme.primaryDark,
                        ),
                    ],
                  ),
                  if (task.notes.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      task.notes,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniTag({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _EmptyGroupNote extends StatelessWidget {
  final String message;

  const _EmptyGroupNote({required this.message});

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: const TextStyle(
        fontSize: 13,
        color: AppTheme.textSecondary,
      ),
    );
  }
}

/// Clean classic card with hairline border, soft elevation, and subtle hover lift.
class _ClassicCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _ClassicCard({
    required this.child,
    required this.padding,
  });

  @override
  State<_ClassicCard> createState() => _ClassicCardState();
}

class _ClassicCardState extends State<_ClassicCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: AppTheme.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isHovered
                ? AppTheme.primary.withValues(alpha: 0.45)
                : AppTheme.border,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isHovered ? 0.07 : 0.03),
              blurRadius: _isHovered ? 16 : 8,
              offset: Offset(0, _isHovered ? 6 : 2),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
