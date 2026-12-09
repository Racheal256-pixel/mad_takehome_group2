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

    return Stack(
      children: [
        // Layered green-and-white backdrop so frosted glass blur is clearly visible.
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.28, 0.62, 1.0],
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
          top: 150,
          left: -50,
          size: 160,
          color: Color(0x4434D399),
        ),
        const _BackgroundOrb(
          bottom: 40,
          right: -30,
          size: 190,
          color: Color(0x3310B981),
        ),

        // Centered responsive container for both phones and wider screens.
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _buildHeroHeader(context, percentage),
                const SizedBox(height: 18),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Task Overview',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ),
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
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroHeader(BuildContext context, int percentage) {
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
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const Text(
                  'Done',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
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
    return _GlassCard(
      tint: Colors.white.withValues(alpha: 0.76),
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
          const SizedBox(height: 16),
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
        ],
      ),
    );
  }

  Widget _buildEncouragementCard(
    ({String title, String message, IconData icon}) feedback,
  ) {
    return _GlassCard(
      tint: const Color(0xFFECFDF5).withValues(alpha: 0.82),
      borderColor: const Color(0xFFA7F3D0).withValues(alpha: 0.9),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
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
