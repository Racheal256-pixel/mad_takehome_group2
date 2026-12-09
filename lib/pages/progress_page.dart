
import 'package:material_ui/material_ui.dart';
import '../models/task.dart';

// PROGRESS PAGE
// Displays statistics based on the shared task list.
class ProgressPage extends StatelessWidget {
  final List<Task> tasks;

  const ProgressPage({
    super.key,
    required this.tasks,
  });

  // Count completed tasks using a loop and an if statement.
  int countCompletedTasks() {
    int completed = 0;

    for (final task in tasks) {
      if (task.isCompleted) {
        completed++;
      }
    }

    return completed;
  }

  @override
  Widget build(BuildContext context) {
    // Calculate task statistics.
    final int totalTasks = tasks.length;
    final int completedTasks = countCompletedTasks();
    final int pendingTasks = totalTasks - completedTasks;

    // Avoid division by zero when there are no tasks.
    final double progress = totalTasks == 0
        ? 0.0
        : completedTasks / totalTasks;

    final int percentage = (progress * 100).round();

    // Dynamic motivational messages.
    String message;
    String messageTitle;
    IconData messageIcon;

    if (totalTasks == 0) {
      messageTitle = 'Ready to get started?';
      message = 'Add your first task and begin your productivity journey!';
      messageIcon = Icons.rocket_launch;
    } else if (completedTasks == totalTasks) {
      messageTitle = 'Amazing! All tasks completed!';
      message = 'You have completed every task. Keep up the excellent work!';
      messageIcon = Icons.emoji_events;
    } else if (progress >= 0.75) {
      messageTitle = 'Excellent progress!';
      message = 'You are almost there. Keep pushing towards your goals!';
      messageIcon = Icons.trending_up;
    } else if (progress >= 0.40) {
      messageTitle = 'Great work!';
      message = 'You are making good progress. Keep going!';
      messageIcon = Icons.thumb_up;
    } else {
      messageTitle = 'Every step counts!';
      message = 'Stay focused and complete your tasks one by one.';
      messageIcon = Icons.lightbulb;
    }

    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Page heading.
        Text(
          'My Progress',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
        ),

        const SizedBox(height: 6),

        Text(
          'Track your productivity and achievements.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),

        const SizedBox(height: 24),

        // Statistics heading.
        Text(
          'Task Overview',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),

        const SizedBox(height: 12),

        // Statistics cards.
        LayoutBuilder(
          builder: (context, constraints) {
            final double cardWidth =
                (constraints.maxWidth - 12) / 2;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _statCard(
                  width: cardWidth,
                  title: 'Total Tasks',
                  count: totalTasks,
                  icon: Icons.assignment,
                  color: Colors.blue,
                ),
                _statCard(
                  width: cardWidth,
                  title: 'Completed',
                  count: completedTasks,
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                _statCard(
                  width: cardWidth,
                  title: 'Pending',
                  count: pendingTasks,
                  icon: Icons.pending_actions,
                  color: Colors.orange,
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 24),

        // Overall progress card.
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Overall Completion',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Linear progress indicator.
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: colors.surfaceContainerHighest,
                  color: colors.primary,
                ),

                const SizedBox(height: 12),

                Text(
                  '$completedTasks out of $totalTasks tasks completed',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Motivational message card.
        Card(
          color: colors.primaryContainer,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  messageIcon,
                  size: 36,
                  color: colors.primary,
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        messageTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colors.onPrimaryContainer,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        message,
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // Reusable statistics card.
  Widget _statCard({
    required double width,
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      width: width,
      child: Card(
        color: color.withAlpha(24),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 30,
                color: color,
              ),

              const SizedBox(height: 12),

              Text(
                '$count',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
