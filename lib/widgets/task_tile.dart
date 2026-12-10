import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../theme/app_theme.dart';

/// Task card with a left accent bar, bold title, and pill tags.
class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    this.onTap,
  });

  Color get _accentColor {
    if (task.isCompleted) return const Color(0xFFD1D5DB);
    switch (task.priority.toLowerCase()) {
      case 'high':
        return AppTheme.primary;
      case 'medium':
        return const Color(0xFFE97316);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dueLabel = task.formattedDueDate;
    final accent = _accentColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: task.isCompleted
              ? const Color(0xFFF9FAFB)
              : AppTheme.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: task.isCompleted
                ? const Color(0xFFE5E7EB)
                : AppTheme.border,
          ),
          boxShadow: task.isCompleted
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Left accent bar
            Container(
              width: 5,
              height: 72,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
            ),

            // Checkbox
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Checkbox(
                value: task.isCompleted,
                activeColor: accent,
                side: BorderSide(color: accent, width: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: (_) => onToggle(),
              ),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: task.isCompleted
                            ? AppTheme.textSecondary
                            : AppTheme.textPrimary,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        _PillTag(
                          label: task.priority,
                          color: accent,
                          filled: !task.isCompleted,
                        ),
                        _PillTag(
                          label: task.category,
                          color: AppTheme.primaryDark,
                          filled: false,
                        ),
                        if (dueLabel != null)
                          _PillTag(
                            icon: Icons.calendar_month_rounded,
                            label: dueLabel,
                            color: const Color(0xFF6B7280),
                            filled: false,
                          ),
                        if (task.notes.isNotEmpty)
                          _PillTag(
                            icon: Icons.sticky_note_2_outlined,
                            label: 'Note',
                            color: const Color(0xFF6B7280),
                            filled: false,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Delete button
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton(
                tooltip: 'Delete task',
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: const Color(0xFFD1D5DB),
                onPressed: onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;
  final IconData? icon;

  const _PillTag({
    required this.label,
    required this.color,
    required this.filled,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: filled ? color.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
