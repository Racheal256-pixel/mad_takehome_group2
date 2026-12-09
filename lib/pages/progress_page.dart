import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';

/// Displays dynamic student task statistics with a green-and-white glass UI.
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

  ({String title, String message, IconData icon}) _encouragingFeedback({
    required int totalTasks,
    required int completedTasks,
    required double progress,
  }) {
    if (totalTasks == 0) {
      return (
        title: 'Ready to get started?',
        message: 'Add your first task and begin your productivity journey!',
        icon: Icons.rocket_launch_rounded,
      );
    }
    if (completedTasks == totalTasks) {
      return (
        title: 'Amazing! All tasks completed!',
        message: 'You have completed every task. Keep up the excellent work!',
        icon: Icons.emoji_events_rounded,
      );
    }
    if (progress >= 0.75) {
      return (
        title: 'Excellent progress!',
        message: 'You are almost there. Keep pushing towards your goals!',
        icon: Icons.trending_up_rounded,
      );
    }
    if (progress >= 0.40) {
      return (
        title: 'Great work!',
        message: 'You are making good progress. Keep going!',
        icon: Icons.thumb_up_rounded,
      );
    }
    return (
      title: 'Every step counts!',
      message: 'Stay focused and complete your tasks one by one.',
      icon: Icons.lightbulb_rounded,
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
          color: AppTheme.primary,
        ),
    ];
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFF064E3B);
      case 'medium':
        return AppTheme.primary;
      default:
        return AppTheme.secondary;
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

    return Stack(
      children: [
        // Layered green-and-white backdrop so frosted glass blur is clearly visible.
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.25, 0.58, 1.0],
                colors: [
                  Color(0xFF065F46),
                  Color(0xFF10B981),
                  Color(0xFFE8F9F0),
                  Color(0xFFFFFFFF),
                ],
              ),
            ),
          ),
        ),
        const _BackgroundOrb(
          top: -30,
          right: -40,
          size: 180,
          color: Color(0x55FFFFFF),
        ),
        const _BackgroundOrb(
          top: 170,
          left: -50,
          size: 160,
          color: Color(0x4434D399),
        ),
        const _BackgroundOrb(
          bottom: 60,
          right: -30,
          size: 190,
          color: Color(0x3310B981),
        ),

        // Centered responsive container for both phones and wider screens.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _buildHeroHeader(context, progress, percentage),
                const SizedBox(height: 18),
                const _SectionHeading(title: 'Task Overview'),
                const SizedBox(height: 10),
                _buildStatGrid(
                  totalTasks: totalTasks,
                  completedTasks: completedTasks,
                  pendingTasks: pendingTasks,
                ),
                const SizedBox(height: 16),
                _buildCompletionCard(
                  context: context,
                  progress: progress,
                  percentage: percentage,
                  completedTasks: completedTasks,
                  totalTasks: totalTasks,
                  pendingTasks: pendingTasks,
                ),
                const SizedBox(height: 16),
                _buildEncouragementCard(feedback),
                const SizedBox(height: 18),
                const _SectionHeading(title: 'Breakdown'),
                const SizedBox(height: 10),
                _buildBreakdowns(),
                const SizedBox(height: 18),
                const _SectionHeading(title: 'Task Focus'),
                const SizedBox(height: 10),
                _buildTaskStatusSection(
                  pendingList: pendingList,
                  completedList: completedList,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroHeader(
    BuildContext context,
    double progress,
    int percentage,
  ) {
    return _GlassCard(
      tint: Colors.white.withValues(alpha: 0.18),
      borderColor: Colors.white.withValues(alpha: 0.45),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Progress',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Track your productivity and achievements.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          // Circular completion ring inside a frosted white badge.
          Container(
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6.5,
                    backgroundColor: AppTheme.primarySoft,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.primary,
                    ),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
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
        icon: Icons.assignment_rounded,
        accent: AppTheme.primaryDark,
      ),
      (
        title: 'Completed',
        count: completedTasks,
        icon: Icons.check_circle_rounded,
        accent: AppTheme.success,
      ),
      (
        title: 'Pending',
        count: pendingTasks,
        icon: Icons.pending_actions_rounded,
        accent: const Color(0xFF059669),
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
    return _GlassCard(
      tint: Colors.white.withValues(alpha: 0.78),
      borderColor: Colors.white.withValues(alpha: 0.85),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 22, color: accent),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: accent,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              title,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionCard({
    required BuildContext context,
    required double progress,
    required int percentage,
    required int completedTasks,
    required int totalTasks,
    required int pendingTasks,
  }) {
    const milestones = [25, 50, 75, 100];

    return _GlassCard(
      tint: Colors.white.withValues(alpha: 0.78),
      borderColor: Colors.white.withValues(alpha: 0.88),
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
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 13,
              backgroundColor: AppTheme.primarySoft,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$completedTasks out of $totalTasks tasks completed',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              Text(
                '$pendingTasks remaining',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Milestone badges that light up as completion increases.
          Row(
            children: [
              for (int i = 0; i < milestones.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _MilestoneBadge(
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
    ({String title, String message, IconData icon}) feedback,
  ) {
    return _GlassCard(
      tint: const Color(0xFFECFDF5).withValues(alpha: 0.84),
      borderColor: const Color(0xFFA7F3D0).withValues(alpha: 0.9),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFA7F3D0),
              ),
            ),
            child: Icon(
              feedback.icon,
              size: 28,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feedback.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  feedback.message,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdowns() {
    final priorityCard = _BreakdownCard(
      title: 'By Priority',
      icon: Icons.flag_rounded,
      entries: _priorityBreakdown(),
      emptyText: 'No tasks to group by priority.',
    );

    final categoryCard = _BreakdownCard(
      title: 'By Category',
      icon: Icons.category_rounded,
      entries: _categoryBreakdown(),
      emptyText: 'No categories yet. Add a task!',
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
    return _GlassCard(
      tint: Colors.white.withValues(alpha: 0.8),
      borderColor: Colors.white.withValues(alpha: 0.9),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTaskGroupHeader(
            icon: Icons.schedule_rounded,
            title: 'Up Next (Pending)',
            count: pendingList.length,
            accent: AppTheme.primaryDark,
          ),
          const SizedBox(height: 10),
          if (pendingList.isEmpty)
            const _EmptyTaskGroupNote(
              message: 'Nothing pending — you are all caught up!',
            )
          else
            for (final task in pendingList)
              _TaskStatusRow(
                task: task,
                priorityColor: _priorityColor(task.priority),
              ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppTheme.border),
          ),
          _buildTaskGroupHeader(
            icon: Icons.task_alt_rounded,
            title: 'Completed Tasks',
            count: completedList.length,
            accent: AppTheme.success,
          ),
          const SizedBox(height: 10),
          if (completedList.isEmpty)
            const _EmptyTaskGroupNote(
              message: 'Complete a task on the Tasks tab to see it here.',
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
    required IconData icon,
    required String title,
    required int count,
    required Color accent,
  }) {
    return Row(
      children: [
        Icon(icon, size: 19, color: accent),
        const SizedBox(width: 8),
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: AppTheme.primaryDark,
        ),
      ),
    );
  }
}

class _MilestoneBadge extends StatelessWidget {
  final String label;
  final bool reached;

  const _MilestoneBadge({
    required this.label,
    required this.reached,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: reached
            ? AppTheme.primary
            : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: reached ? AppTheme.primary : AppTheme.border,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            reached ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            size: 13,
            color: reached ? Colors.white : AppTheme.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: reached ? Colors.white : AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<({String label, int completed, int total, Color color})> entries;
  final String emptyText;

  const _BreakdownCard({
    required this.title,
    required this.icon,
    required this.entries,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      tint: Colors.white.withValues(alpha: 0.78),
      borderColor: Colors.white.withValues(alpha: 0.88),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppTheme.primaryDark),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
              if (i > 0) const SizedBox(height: 10),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              entry.label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              '${entry.completed}/${entry.total}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: entry.color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: AppTheme.primarySoft,
            valueColor: AlwaysStoppedAnimation<Color>(entry.color),
          ),
        ),
      ],
    );
  }
}

class _TaskStatusRow extends StatelessWidget {
  final Task task;
  final Color priorityColor;

  const _TaskStatusRow({
    required this.task,
    required this.priorityColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: task.isCompleted
            ? AppTheme.primarySoft.withValues(alpha: 0.55)
            : Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: task.isCompleted
              ? const Color(0xFFA7F3D0)
              : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            task.isCompleted
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 19,
            color: task.isCompleted ? AppTheme.success : AppTheme.primary,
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
                  ],
                ),
              ],
            ),
          ),
        ],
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
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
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

class _EmptyTaskGroupNote extends StatelessWidget {
  final String message;

  const _EmptyTaskGroupNote({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.scaffoldBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: 13,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }
}

/// Reusable frosted-glass card with backdrop blur, translucent tint, and border.
class _GlassCard extends StatelessWidget {
  final Widget child;
  final Color tint;
  final Color borderColor;
  final EdgeInsetsGeometry padding;

  const _GlassCard({
    required this.child,
    required this.tint,
    required this.borderColor,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryDark.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Soft decorative background circle to enhance the frosted-glass effect.
class _BackgroundOrb extends StatelessWidget {
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double size;
  final Color color;

  const _BackgroundOrb({
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}
